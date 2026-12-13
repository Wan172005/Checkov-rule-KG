provider "aws" {
  region = "us-east-1"
}

resource "aws_eks_identity_provider_config" "oidc_provider" {
  cluster_name = "example"

  oidc {
    client_id                     = "sts.amazonaws.com"
    identity_provider_config_name = "example-oidc-provider"
    issuer_url                    = "https://oidc.eks.us-east-1.amazonaws.com/id/example-issuer"
  }
}