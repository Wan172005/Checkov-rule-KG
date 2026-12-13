provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      }
    ]
  })
}

resource "aws_redshift_cluster" "my_cluster" {
  cluster_identifier = "my-redshift-cluster"
  node_type         = "dc2.large"
  number_of_nodes   = 2
  database_name     = "mydatabase"
  master_username   = "admin"
  master_password   = "Password123!"
  iam_roles         = [aws_iam_role.redshift_role.arn]

  tags = {
    Name = "MyRedshiftCluster"
  }
}

resource "aws_redshift_resource_policy" "example_policy" {
  cluster_identifier = aws_redshift_cluster.my_cluster.id
  policy             = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = "*"
        Action   = "redshift:JoinGroup"
        Resource = "*"
        Condition = {
          StringEquals = {
            "redshift:Database" = "mydatabase"
          }
        }
      }
    ]
  })
}