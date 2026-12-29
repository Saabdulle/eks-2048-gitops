(
  set -o pipefail
  printf 'Google App Password for awsgmailacc@gmail.com: '
  IFS= read -rs smtp_password
  printf '\n'

  smtp_password="${smtp_password// /}"
  if [[ ${#smtp_password} -ne 16 ]]; then
    printf 'Expected 16 characters after removing spaces.\n' >&2
    exit 1
  fi

  printf 'GF_SMTP_USER=%s\nGF_SMTP_PASSWORD=%s\n' \
    'awsgmailacc@gmail.com' "$smtp_password" |
    kubectl -n monitoring create secret generic grafana-smtp \
      --from-env-file=/dev/stdin --dry-run=client -o yaml |
    kubectl apply -f -
)