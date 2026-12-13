terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = "~> 2.0"
    }
  }
  required_version = ">= 1.3.0"
}

provider "aws" {
  region = "us-west-2" # Specify your desired AWS region
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.eks_cluster.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.eks_auth.token
}

provider "helm" {
  kubernetes {
    host                   = data.aws_eks_cluster.eks_cluster.endpoint
    cluster_ca_certificate = base64decode(data.aws_eks_cluster.eks_cluster.certificate_authority[0].data)
    token                  = data.aws_eks_cluster_auth.eks_auth.token
  }
}

data "aws_caller_identity" "current" {}

data "aws_ecr_repository" "repository" {
  name = "my-ecr-repository" # Replace with your ECR repository name
}

data "aws_ecr_image" "stable_image" {
  repository_name = data.aws_ecr_repository.repository.name
  image_tag       = "stable"
}

locals {
  image_tag    = "stable"
  aws_tags     = {
    Environment = terraform.workspace
    Owner       = data.aws_caller_identity.current.account_id
  }
  workspace_name = terraform.workspace
}

module "eks" {
  source          = "terraform-aws-modules/eks/aws"
  cluster_name    = "my-eks-cluster"
  cluster_version = "1.24"
  subnets         = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs
  vpc_id          = "vpc-12345678" # Replace with your VPC ID

  node_groups = {
    default = {
      desired_capacity = 2
      max_capacity     = 3
      min_capacity     = 1
      instance_type    = "t3.medium"
    }
  }

  tags = local.aws_tags
}

data "aws_eks_cluster" "eks_cluster" {
  name = module.eks.cluster_name
}

data "aws_eks_cluster_auth" "eks_auth" {
  name = module.eks.cluster_name
}