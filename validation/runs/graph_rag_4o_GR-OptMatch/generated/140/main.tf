provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "my-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  skip_final_snapshot = true
  publicly_accessible = false
  tags = {
    Environment = "Production"
  }
}

resource "aws_redshift_usage_limit" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  feature_type       = "concurrency-scaling"
  limit_type         = "time"
  amount             = 60
  breach_action      = "log"
  tags = {
    Name = "ConcurrencyScalingLimit"
  }
}