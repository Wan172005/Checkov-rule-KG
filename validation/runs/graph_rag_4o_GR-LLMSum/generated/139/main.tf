provider "aws" {
  region = "us-west-2"
}

resource "aws_redshift_cluster" "single_node_cluster" {
  cluster_identifier = "single-node-redshift"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123!"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  tags = {
    Environment = "Development"
    Project     = "RedshiftCluster"
  }
}