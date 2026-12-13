provider "aws" {
  region = "us-west-2"
}

data "aws_caller_identity" "current" {}

locals {
  image_tag        = "stable"
  aws_tags         = {
    Environment = "dev"
    Project     = "example"
  }
  workspace_name   = "example-workspace"
}

data "aws_ecr_image" "latest_stable" {
  repository_name = "example-repo"
  most_recent     = true

  filter {
    name   = "tagStatus"
    values = ["TAGGED"]
  }

  filter {
    name   = "tag"
    values = [local.image_tag]
  }
}

module "eks" {
  source                = "terraform-aws-modules/eks/aws"
  cluster_name          = "example-eks-cluster"
  cluster_version       = "1.21"
  subnets               = ["subnet-abcde123", "subnet-abcde456"]
  vpc_id                = "vpc-abcde789"
  node_groups = {
    eks_nodes = {
      desired_capacity = 2
      max_capacity     = 3
      min_capacity     = 1

      instance_type = "t3.medium"
      key_name      = "my-key"
      tags          = local.aws_tags
    }
  }

  tags = local.aws_tags
}

output "eks_cluster_name" {
  value = module.eks.cluster_id
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "kubeconfig" {
  value = module.eks.kubeconfig
}

provider "kubernetes" {
  config_path = module.eks.kubeconfig
}

provider "helm" {
  kubernetes {
    config_path = module.eks.kubeconfig
  }
}