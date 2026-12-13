provider "aws" {
  region = "us-east-1"
}

# Create an IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name = "RedshiftAccessRole"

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

# Attach a policy to the IAM Role to allow S3 access
resource "aws_iam_policy" "redshift_s3_access" {
  name        = "RedshiftS3AccessPolicy"
  description = "Policy to allow Redshift access to S3"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_s3_access_attachment" {
  policy_arn = aws_iam_policy.redshift_s3_access.arn
  role       = aws_iam_role.redshift_role.name
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPass123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Associate IAM Role
  iam_roles = [aws_iam_role.redshift_role.arn]
}

# Associate IAM Role with the Redshift Cluster
resource "aws_redshift_cluster_iam_roles" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  iam_role_arns      = [aws_iam_role.redshift_role.arn]
}