provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123!"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2

  tags = {
    Environment = "Production"
  }
}

resource "aws_redshift_usage_limit" "concurrency_scaling_limit" {
  cluster_identifier = aws_redshift_cluster.example.id
  feature_type       = "concurrency-scaling"
  limit_type         = "time"
  amount             = 60

  breach_action = "log" # Optional: Default is "log"
  period        = "monthly" # Optional: Default is "monthly"
}