provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
}

# Create Subnets
resource "aws_subnet" "example_subnet" {
  vpc_id                  = aws_vpc.example_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
}

resource "aws_subnet" "example_subnet_2" {
  vpc_id                  = aws_vpc.example_vpc.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
}

# Create a Subnet Group for Redshift
resource "aws_redshift_subnet_group" "example_subnet_group" {
  name       = "example-subnet-group"
  subnet_ids = [aws_subnet.example_subnet.id, aws_subnet.example_subnet_2.id]
}

# Create a Security Group for Redshift
resource "aws_security_group" "example_sg" {
  name        = "redshift-sg"
  description = "Allow Redshift access"
  vpc_id      = aws_vpc.example_vpc.id

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create an IAM Role for Redshift
resource "aws_iam_role" "redshift_role" {
  name               = "redshift-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "redshift.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "redshift_policy_attachment" {
  role       = aws_iam_role.redshift_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRedshiftFullAccess"
}

# Create the Redshift Cluster
resource "aws_redshift_cluster" "example_cluster" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "Admin1234"
  node_type          = "dc2.large"
  number_of_nodes    = 2
  cluster_type       = "multi-node"
  cluster_subnet_group_name = aws_redshift_subnet_group.example_subnet_group.name
  vpc_security_group_ids    = [aws_security_group.example_sg.id]
  iam_roles                 = [aws_iam_role.redshift_role.arn]
}

# Create Endpoint Access for the Redshift Cluster
resource "aws_redshift_endpoint_access" "example_endpoint_access" {
  cluster_identifier = aws_redshift_cluster.example_cluster.cluster_identifier
  endpoint_name      = "example-endpoint"
  subnet_group_name  = aws_redshift_subnet_group.example_subnet_group.name
  vpc_security_group_ids = [aws_security_group.example_sg.id]
}