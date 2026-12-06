terraform {
  required_providers {
    helm = {
      source = "hashicorp/helm"
    }
  }
}

resource "helm_release" "this" {
  name             = "cert-manager"
  namespace        = "cert-manager"
  create_namespace = true

  repository = "oci://quay.io/jetstack/charts"
  chart      = "cert-manager"
  version    = var.chart_version

  wait    = true
  timeout = 300

  set = [
    {
      name  = "crds.enabled"
      value = "true"
    }
  ]
}