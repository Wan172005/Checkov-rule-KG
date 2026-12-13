provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "single_node_cluster" {
  cluster_identifier = "my-redshift-cluster"
  database_name      = "mydatabase"
  master_username    = "adminuser"
  master_password    = "SecurePass123" # Ensure this meets AWS password requirements
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Optional: Tags for resource identification
  tags = {
    Name        = "MyRedshiftCluster"
    Environment = "Production"
  }
}