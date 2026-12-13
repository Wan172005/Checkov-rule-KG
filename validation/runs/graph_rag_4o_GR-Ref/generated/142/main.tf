provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Optional configurations
  automated_snapshot_retention_period = 1
  publicly_accessible                 = false
  skip_final_snapshot                 = true
  tags = {
    Environment = "Production"
  }
}

resource "aws_redshift_snapshot_schedule" "example" {
  identifier = "tf-redshift-snapshot-schedule"
  definitions = [
    "rate(12 hours)",
  ]

  tags = {
    Name = "12-hour-snapshot-schedule"
  }
}

resource "aws_redshift_snapshot_schedule_association" "example" {
  cluster_identifier  = aws_redshift_cluster.example.id
  schedule_identifier = aws_redshift_snapshot_schedule.example.id
}