provider "aws" {
  region = "us-east-1"
}

# Create an IAM role for Redshift with a policy allowing access to S3
resource "aws_iam_role" "redshift_role" {
  name               = "RedshiftAccessRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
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

resource "aws_iam_policy" "s3_access_policy" {
  name        = "RedshiftS3AccessPolicy"
  description = "Policy to allow Redshift access to S3"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          "arn:aws:s3:::my-redshift-bucket",
          "arn:aws:s3:::my-redshift-bucket/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_s3_policy" {
  policy_arn = aws_iam_policy.s3_access_policy.arn
  role       = aws_iam_role.redshift_role.name
}

# Create the Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  number_of_nodes    = 2
  cluster_type       = "multi-node"
  iam_roles          = [aws_iam_role.redshift_role.arn]
}

# Attach IAM role to the Redshift cluster
resource "aws_redshift_cluster_iam_roles" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  iam_role_arns      = [aws_iam_role.redshift_role.arn]
}