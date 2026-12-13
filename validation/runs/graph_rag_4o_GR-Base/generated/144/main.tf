provider "aws" {
  region = "us-east-1"
}

# VPC Security Group for Redshift
resource "aws_security_group" "redshift_sg" {
  name        = "redshift-security-group"
  description = "Security group for Redshift cluster"

  ingress {
    from_port   = 5439
    to_port     = 5439
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow access from all IPs (adjust as needed for security)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Subnet Group for Redshift
resource "aws_redshift_subnet_group" "redshift_subnet_group" {
  name       = "redshift-subnet-group"
  description = "Subnet group for Redshift cluster"
  subnet_ids = [
    aws_subnet.us_east_1a.id,
    aws_subnet.us_east_1b.id
  ]
}

# Example Subnets (replace with your actual subnet IDs)
resource "aws_subnet" "us_east_1a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
}

resource "aws_subnet" "us_east_1b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
}

# Example VPC (replace with your actual VPC configuration)
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

# Redshift Cluster
resource "aws_redshift_cluster" "redshift_cluster" {
  cluster_identifier = "high-availability-cluster"
  database_name      = "mydatabase"
  master_username    = "adminuser"
  master_password    = var.master_password
  node_type          = "dc2.large"
  cluster_type       = "multi-node"
  number_of_nodes    = 2
  cluster_subnet_group_name = aws_redshift_subnet_group.redshift_subnet_group.name
  vpc_security_group_ids    = [aws_security_group.redshift_sg.id]
  publicly_accessible       = false
}

# Variable for Master Password
variable "master_password" {
  description = "The master password for the Redshift cluster"
  type        = string
  default     = "SecurePass123!" # Replace with a secure password
}