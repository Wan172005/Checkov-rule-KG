terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-west-2"

  default_tags {
    tags = {
      Environment = "Production"
      Project     = "EKS-OIDC-Setup"
    }
  }
}

resource "aws_eks_identity_provider_config" "oidc" {
  cluster_name = "example"

  oidc {
    client_id                     = "my-client-id"
    identity_provider_config_name = "example-oidc-config"
    issuer_url                    = "https://oidc.eks.us-west-2.amazonaws.com/id/EXAMPLE1234567890"
  }

  tags = {
    Name = "example-oidc-config"
  }
}