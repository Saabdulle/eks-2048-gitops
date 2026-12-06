terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"

  default_tags {
    tags = {
      Project    = "eks-2048-gitops"
      managed_by = "terraform"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}