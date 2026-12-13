provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-cluster-role"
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

resource "aws_iam_policy" "redshift_policy" {
  name        = "redshift-policy"
  description = "Policy for Redshift cluster access"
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
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = aws_iam_policy.redshift_policy.arn
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  iam_roles          = [aws_iam_role.redshift_role.arn]
}

resource "aws_redshift_subnet_group" "example" {
  name       = "redshift-subnet-group"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs
}

resource "aws_redshift_endpoint_access" "example" {
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
  endpoint_name      = "example-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.example.name
}