provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_snapshot_role" {
  name = "redshift-snapshot-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "redshift_snapshot_policy" {
  name   = "redshift-snapshot-policy"
  role   = aws_iam_role.redshift_snapshot_role.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action = [
          "redshift:CreateClusterSnapshot",
          "redshift:CopyClusterSnapshot",
          "redshift:DeleteClusterSnapshot"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier = "my-redshift-cluster"
  database_name      = "mydb"
  master_username    = "adminuser"
  master_password    = "SecurePass123"
  node_type          = "dc2.large"
  number_of_nodes    = 2
  cluster_type       = "multi-node"
  iam_roles          = [aws_iam_role.redshift_snapshot_role.arn]

  snapshot_copy {
    destination_region = "us-east-2"
    retention_period   = 7
  }

  tags = {
    Environment = "Production"
  }
}