provider "aws" {
  region = "us-west-2"
}

# Create a KMS Key for Secrets Manager
resource "aws_kms_key" "rds_secrets_key" {
  description             = "KMS key for RDS Secrets Manager"
  deletion_window_in_days = 30
}

# Create a Secrets Manager secret for the RDS master password
resource "aws_secretsmanager_secret" "rds_master_password" {
  name        = "rds-master-password"
  kms_key_id  = aws_kms_key.rds_secrets_key.arn
  description = "Secret for RDS master password"
}

# Create an RDS instance with managed master password
resource "aws_db_instance" "example" {
  allocated_storage    = 20
  db_name              = "exampledb"
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  manage_master_user_password = true
  master_user_secret_kms_key_id = aws_kms_key.rds_secrets_key.arn
  db_subnet_group_name = aws_db_subnet_group.example.name
  skip_final_snapshot  = true
  storage_encrypted    = true
  tags = {
    Name = "example-rds-instance"
  }
}

# Create a DB Subnet Group for the RDS instance
resource "aws_db_subnet_group" "example" {
  name       = "example-db-subnet-group"
  subnet_ids = [
    aws_subnet.example1.id,
    aws_subnet.example2.id
  ]
  description = "Subnet group for RDS instance"
}

# Create VPC resources (subnets, security group, etc.)
resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "example1" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"
}

resource "aws_subnet" "example2" {
  vpc_id            = aws_vpc.example.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
}

resource "aws_security_group" "example" {
  name        = "example-security-group"
  description = "Security group for RDS instance"
  vpc_id      = aws_vpc.example.id

  ingress {
    from_port   = 3306
    to_port     = 3306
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