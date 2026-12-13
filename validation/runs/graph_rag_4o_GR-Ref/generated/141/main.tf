provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  instance_tenancy = "default"

  tags = {
    Name = "main-vpc"
  }
}

# Create an IAM role for Redshift
resource "aws_iam_role" "redshift_role" {
  name = "redshift-iam-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a managed policy to the IAM role
resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess" # Example policy
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPassword123!"
  node_type          = "dc2.large"
  number_of_nodes    = 2
  cluster_type       = "multi-node"
  iam_roles          = [aws_iam_role.redshift_role.arn]
  publicly_accessible = false

  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create a Redshift endpoint authorization
resource "aws_redshift_endpoint_authorization" "example" {
  account            = "012345678910"
  cluster_identifier = aws_redshift_cluster.example.cluster_identifier
}