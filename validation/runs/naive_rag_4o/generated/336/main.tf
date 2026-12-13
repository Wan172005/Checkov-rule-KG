provider "aws" {
  region = "us-east-1"
}

# Define public subnets
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "public_subnet_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
}

# Security group for RDS instance
resource "aws_security_group" "rds_sg" {
  vpc_id = aws_vpc.main.id

  ingress {
    from_port   = 5432
    to_port     = 5432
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

# IAM role for RDS
resource "aws_iam_role" "rds_iam_role" {
  name               = "rds-iam-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
      }
    ]
  })
}

# Attach policy to IAM role
resource "aws_iam_role_policy_attachment" "rds_iam_policy_attachment" {
  role       = aws_iam_role.rds_iam_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSFullAccess"
}

# RDS instance
resource "aws_db_instance" "postgresql_instance" {
  identifier              = "airbyte-test-db"
  engine                  = "postgres"
  engine_version          = "15.2"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "airbyte_user"
  password                = "airbyte_password"
  db_name                 = "airbyte_test_db"
  skip_final_snapshot     = true
  apply_immediately       = true
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.rds_sg.id]
  subnet_group_name       = aws_db_subnet_group.rds_subnet_group.name
  iam_database_authentication_enabled = true
}

# Subnet group for RDS
resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "rds-public-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]
  description = "Subnet group for RDS instance in public subnets"
}

output "db_endpoint" {
  value = aws_db_instance.postgresql_instance.endpoint
}

output "db_username" {
  value = aws_db_instance.postgresql_instance.username
}