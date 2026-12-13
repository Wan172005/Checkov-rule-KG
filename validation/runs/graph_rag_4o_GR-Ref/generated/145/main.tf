provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "primary" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  availability_zone  = "us-east-1a" # Optional, can be omitted for automatic selection

  # Enable snapshot replication to us-east-2
  snapshot_copy {
    destination_region = "us-east-2"
    retention_period   = 7 # Retain snapshots for 7 days in the destination region
  }

  tags = {
    Environment = "Production"
    Project     = "RedshiftCluster"
  }
}