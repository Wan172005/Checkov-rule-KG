provider "aws" {
  region = "us-east-1"
}

# Create a KMS Key for Secrets Manager and RDS encryption
resource "aws_kms_key" "example" {
  description             = "KMS key for RDS and Secrets Manager"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

# Create an IAM Role for RDS
resource "aws_iam_role" "rds_role" {
  name = "rds-example-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Create a Subnet for the RDS instance
resource "aws_subnet" "example" {
  vpc_id     = "vpc-12345678" # Replace with your VPC ID
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "example-subnet"
  }
}

# Create the RDS instance with Secrets Manager integration
resource "aws_db_instance" "example" {
  allocated_storage             = 20
  db_name                       = "exampledb"
  engine                        = "mysql"
  engine_version                = "8.0"
  instance_class                = "db.t3.micro"
  manage_master_user_password   = true
  master_user_secret_kms_key_id = aws_kms_key.example.key_id
  username                      = "admin"
  storage_encrypted             = true
  db_subnet_group_name          = aws_subnet.example.id

  tags = {
    Name = "example-rds-instance"
  }
}