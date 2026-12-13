provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "single_node_cluster" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "adminuser"
  master_password    = "Admin1234" # Ensure this meets Redshift's password requirements
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Optional configurations
  publicly_accessible = false
  tags = {
    Environment = "Development"
    Project     = "RedshiftCluster"
  }
}