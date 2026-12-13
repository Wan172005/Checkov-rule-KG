provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "default" {
  cluster_identifier          = "tf-redshift-cluster"
  database_name               = "mydb"
  master_username             = "adminuser"
  master_password             = "StrongPassword123"
  node_type                   = "dc2.large"
  cluster_type                = "single-node"
  automated_snapshot_retention_period = 1
  port                        = 5439
  tags = {
    Name = "RedshiftCluster"
  }
}

resource "aws_redshift_snapshot_schedule" "default" {
  identifier  = "tf-redshift-snapshot-schedule"
  definitions = [
    "rate(12 hours)"
  ]
  description = "Snapshot schedule to create snapshots every 12 hours"
}

resource "aws_redshift_snapshot_schedule_association" "default" {
  cluster_identifier  = aws_redshift_cluster.default.id
  schedule_identifier = aws_redshift_snapshot_schedule.default.id
}