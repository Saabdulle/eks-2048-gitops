#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$repo_root/.env"

: "${AWS_ACCOUNT_ID:?Set AWS_ACCOUNT_ID in .env}"

repository_uri="${AWS_ACCOUNT_ID}.dkr.ecr.eu-west-2.amazonaws.com/eks-2048"

kubectl wait --for=condition=Established --timeout=120s \
  crd/imageupdaters.argocd-image-updater.argoproj.io

sed "s|[$]{ecr_repository_uri}|${repository_uri}|g" \
  "$repo_root/kubernetes/image-updater.yml.tftpl" |
  kubectl apply -f -