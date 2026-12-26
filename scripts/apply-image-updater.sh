#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
template="$repo_root/kubernetes/image-updater.yml.tftpl"

region="eu-west-2"
repository="eks-2048"

repository_uri="$(aws ecr describe-repositories \
  --region "$region" \
  --repository-names "$repository" \
  --query 'repositories[0].repositoryUri' \
  --output text \
  --no-cli-pager)"

if [[ -z "$repository_uri" || "$repository_uri" == "None" ]]; then
  printf 'Could not find ECR repository %s in %s.\n' "$repository" "$region" >&2
  exit 1
fi

kubectl wait --for=condition=Established --timeout=120s \
  crd/imageupdaters.argocd-image-updater.argoproj.io

sed "s|[$]{ecr_repository_uri}|${repository_uri}|g" "$template" |
  kubectl apply -f -