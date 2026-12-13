provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "ExamplePass123" # Ensure this meets AWS password requirements
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Optional settings for snapshots
  automated_snapshot_retention_period = 1 # Retain automated snapshots for 1 day
  publicly_accessible                 = false
  skip_final_snapshot                 = true
}

resource "aws_redshift_snapshot_schedule" "example" {
  identifier  = "tf-redshift-snapshot-schedule"
  definitions = [
    "rate(12 hours)",
  ]
}

resource "aws_redshift_snapshot_schedule_association" "example" {
  cluster_identifier  = aws_redshift_cluster.example.id
  schedule_identifier = aws_redshift_snapshot_schedule.example.id
}