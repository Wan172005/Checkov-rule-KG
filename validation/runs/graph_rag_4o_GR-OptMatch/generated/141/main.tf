terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  node_type          = "dc2.large"
  number_of_nodes    = 2
  master_username    = "adminuser"
  master_password    = "SecurePassword123!"
  database_name      = "exampledb"
  cluster_type       = "multi-node"

  # Optional configurations
  publicly_accessible = false
  encrypted           = true
}

# Create a Redshift Endpoint Authorization
resource "aws_redshift_endpoint_authorization" "example" {
  account           = "012345678910"
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
}