provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "primary" {
  cluster_identifier = "redshift-cluster-us-east-1"
  database_name      = "mydatabase"
  master_username    = "adminuser"
  master_password    = "SecurePass123!"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  skip_final_snapshot = true

  # Enable snapshot replication to us-east-2
  snapshot_copy {
    destination_region = "us-east-2"
    grant_name         = "redshift-snapshot-copy-grant"
  }

  tags = {
    Environment = "Production"
    Project     = "RedshiftReplication"
  }
}

resource "aws_redshift_snapshot_copy_grant" "snapshot_copy_grant" {
  snapshot_copy_grant_name = "redshift-snapshot-copy-grant"
  kms_key_id               = aws_kms_key.redshift_kms_key.arn
}

resource "aws_kms_key" "redshift_kms_key" {
  description = "KMS key for Redshift snapshot replication"
  tags = {
    Environment = "Production"
    Project     = "RedshiftReplication"
  }
}