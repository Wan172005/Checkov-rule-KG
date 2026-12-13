provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name     = "exampledb"
  master_username   = "admin"
  master_password   = "SuperSecretPassword123"
  node_type         = "dc2.large"
  cluster_type      = "single-node"
  port              = 5439
  automated_snapshot_retention_period = 1

  tags = {
    Name = "ExampleRedshiftCluster"
  }
}

resource "aws_iam_role" "redshift_role" {
  name = "example_redshift_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy" "redshift_policy" {
  name   = "example_redshift_policy"
  role   = aws_iam_role.redshift_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "*"
      },
    ]
  })
}

resource "aws_redshift_cluster_parameter_group" "example" {
  name   = "example-cluster-parameter-group"
  family = "redshift-1.0"

  parameter {
    name  = "snapshot_schedule"
    value = "12 hours"
  }
}

output "cluster_id" {
  value = aws_redshift_cluster.example.id
}