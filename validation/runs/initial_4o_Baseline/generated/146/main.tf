provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "redshift_role" {
  name = "RedshiftRole"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_role_policy" "redshift_policy" {
  name   = "RedshiftPolicy"
  role   = aws_iam_role.redshift_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "s3:*"
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_redshift_cluster" "my_redshift_cluster" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  master_username   = "awsuser"
  master_password   = "SuperSecretPassword1!"
  db_name           = "mydatabase"
  cluster_type      = "single-node"

  iam_roles = [aws_iam_role.redshift_role.arn]
  tags = {
    Name = "MyRedshiftCluster"
  }
}