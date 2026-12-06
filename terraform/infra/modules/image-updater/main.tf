terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }

    helm = {
      source = "hashicorp/helm"
    }
  }
}

data "aws_caller_identity" "current" {}

resource "aws_iam_role" "image_updater" {
  name = "eks-2048-image-updater"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "pods.eks.amazonaws.com" }
      Action    = ["sts:AssumeRole", "sts:TagSession"]
    }]
  })
}

resource "aws_iam_role_policy" "ecr_read" {
  name = "read-eks-2048-ecr"
  role = aws_iam_role.image_updater.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ecr:GetAuthorizationToken"
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "ecr:ListImages",
          "ecr:DescribeImages",
          "ecr:BatchGetImage",
          "ecr:GetDownloadUrlForLayer",
          "ecr:BatchCheckLayerAvailability"
        ]
        Resource = "arn:aws:ecr:eu-west-2:${data.aws_caller_identity.current.account_id}:repository/eks-2048"
      }
    ]
  })
}

resource "aws_eks_pod_identity_association" "image_updater" {
  cluster_name    = "eks-2048"
  namespace       = "argocd"
  service_account = "argocd-image-updater"
  role_arn        = aws_iam_role.image_updater.arn

  depends_on = [aws_iam_role_policy.ecr_read]
}

resource "helm_release" "this" {
  name       = "argocd-image-updater"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-image-updater"
  version    = "1.3.2"
  namespace  = "argocd"
  wait       = true

  values = [yamlencode({
    serviceAccount = {
      create = true
      name   = aws_eks_pod_identity_association.image_updater.service_account
    }

    config = {
      registries = [{
        name        = "Amazon ECR"
        prefix      = "${data.aws_caller_identity.current.account_id}.dkr.ecr.eu-west-2.amazonaws.com"
        api_url     = "https://${data.aws_caller_identity.current.account_id}.dkr.ecr.eu-west-2.amazonaws.com"
        credentials = "ext:/scripts/ecr-login.sh"
        credsexpire = "10h"
      }]
    }

    authScripts = {
      enabled = true
      scripts = {
        "ecr-login.sh" = <<-SCRIPT
          #!/bin/sh
          set -eu
          password="$(aws ecr get-login-password --region eu-west-2)"
          printf 'AWS:%s\n' "$password"
        SCRIPT
      }
    }
  })]
}