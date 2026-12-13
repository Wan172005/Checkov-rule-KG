provider "aws" {
  region = "us-east-1"
}

# Create an IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name = "redshift-iam-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM Role to allow access to S3
resource "aws_iam_role_policy" "redshift_policy" {
  name   = "redshift-s3-access-policy"
  role   = aws_iam_role.redshift_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Resource = "*"
      }
    ]
  })
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier          = "example-redshift-cluster"
  node_type                   = "dc2.large"
  master_username             = "adminuser"
  master_password             = "AdminPassword123"
  cluster_type                = "single-node"
  database_name               = "exampledb"
  port                        = 5439
  automated_snapshot_retention_period = 1

  # Associate the IAM role during cluster creation
  iam_roles = [aws_iam_role.redshift_role.arn]
}

# Associate the IAM Role with the Redshift Cluster
resource "aws_redshift_cluster_iam_roles" "redshift_iam_roles" {
  cluster_identifier = aws_redshift_cluster.redshift_cluster.cluster_identifier
  iam_role_arns      = [aws_iam_role.redshift_role.arn]
}