provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-cluster-role"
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

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

resource "aws_redshift_cluster" "high_availability_cluster" {
  cluster_identifier = "high-availability-cluster"
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  master_username    = "adminuser"
  master_password    = "SecurePassword123!"
  database_name      = "highavailabilitydb"
  encrypted          = true
  publicly_accessible = true
  multi_az           = true
  availability_zone  = "us-east-1a" # Primary AZ
  cluster_subnet_group_name = aws_redshift_subnet_group.redshift_subnet_group.name
  default_iam_role_arn = aws_iam_role.redshift_role.arn

  tags = {
    Environment = "Production"
    Project     = "HighAvailabilityRedshift"
  }
}

resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  description = "Subnet group for Redshift cluster"

  subnet_ids = [
    aws_subnet.subnet_a.id,
    aws_subnet.subnet_b.id
  ]
}

resource "aws_vpc" "redshift_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "subnet_a" {
  vpc_id            = aws_vpc.redshift_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_b" {
  vpc_id            = aws_vpc.redshift_vpc.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}