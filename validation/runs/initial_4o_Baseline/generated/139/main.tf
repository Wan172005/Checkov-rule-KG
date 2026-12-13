provider "aws" {
  region = "us-west-2"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  node_type         = "dc2.large"
  master_username   = "masteruser"
  master_password   = "YourPassword123"  # Ensure to use a strong password
  db_name           = "exampledb"
  cluster_type      = "single-node"
  iam_roles         = [aws_iam_role.redshift_role.arn]

  # Optional: Configure enhanced VPC routing
  enhanced_vpc_routing = true

  tags = {
    Name = "Example Redshift Cluster"
  }
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "redshift.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_role_policy_attachment" "redshift_s3_access" {
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonS3ReadOnlyAccess"
  role       = aws_iam_role.redshift_role.name
}