#!/usr/bin/env bash
set -euo pipefail
source ./.env

: "${AWS_ACCOUNT_ID:?Set AWS_ACCOUNT_ID in .env}"
: "${IMAGE_TAG:?Set IMAGE_TAG in .env}"

IMAGE="${AWS_ACCOUNT_ID}.dkr.ecr.eu-west-2.amazonaws.com/eks-2048:${IMAGE_TAG}"

export ECR_REPOSITORY_URI="${IMAGE%:*}"
export IMAGE_TAG="${IMAGE##*:}"

command -v envsubst >/dev/null || {
  echo "Install envsubst first with: brew install gettext"
  exit 1
}

aws eks update-kubeconfig --region eu-west-2 --name eks-2048
kubectl get nodes

kubectl -n cert-manager rollout status deployment/cert-manager --timeout=120s
kubectl apply -f kubernetes/cert-manager.yml
kubectl wait --for=condition=Ready \
  clusterissuer/letsencrypt-staging --timeout=120s

helm upgrade --install nginx-ingress oci://ghcr.io/nginx/charts/nginx-ingress \
  --namespace nginx-ingress \
  --create-namespace \
  --version 2.9.1 \
  -f kubernetes/nginx-ingress.yml \
  --wait --timeout 10m

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
kubectl -n argocd rollout status deployment/argocd-server --timeout=5m

envsubst '${ECR_REPOSITORY_URI} ${IMAGE_TAG}' \
  < kubernetes/application.yml | kubectl apply -f -

kubectl -n nginx-ingress get svc nginx-ingress-controller
kubectl -n argocd get application game-2048

if [[ -t 1 && -z "${CI:-}" ]]; then
  ARGOCD_PASSWORD=$(kubectl -n argocd get secret argocd-initial-admin-secret \
    --ignore-not-found \
    -o go-template='{{.data.password | base64decode}}')

  if [[ -n "$ARGOCD_PASSWORD" ]]; then
    printf '\nArgo CD username: admin\nArgo CD initial password: %s\n' \
      "$ARGOCD_PASSWORD"
  else
    printf '\nArgo CD initial password secret is absent. Use your existing password.\n'
  fi

  unset ARGOCD_PASSWORD
fi