provider "aws" {
  region = "us-east-1"
}

# Create a custom VPC
resource "aws_vpc" "custom_vpc" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "custom-vpc"
  }
}

# Create a subnet in the custom VPC
resource "aws_subnet" "custom_subnet" {
  vpc_id            = aws_vpc.custom_vpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  tags = {
    Name = "custom-subnet"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_sg" {
  name        = "db-security-group"
  description = "Allow database access"
  vpc_id      = aws_vpc.custom_vpc.id

  # Allow inbound access on PostgreSQL default port (5432)
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "db-security-group"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgres_instance" {
  allocated_storage      = 20
  db_name                = "mydatabase"
  engine                 = "postgres"
  engine_version         = "13.4"
  instance_class         = "db.t3.micro"
  username               = "admin"
  password               = "securepassword123"
  vpc_security_group_ids = [aws_security_group.db_sg.id]
  db_subnet_group_name   = aws_db_subnet_group.custom_subnet_group.name
  backup_retention_period = 5
  backup_window          = "03:00-06:00"
  skip_final_snapshot    = true

  tags = {
    Name = "postgres-instance"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "custom_subnet_group" {
  name       = "custom-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "custom-subnet-group"
  }
}

# Create a backup vault
resource "aws_backup_vault" "db_backup_vault" {
  name = "db-backup-vault"

  tags = {
    Name = "db-backup-vault"
  }
}

# Create a backup plan
resource "aws_backup_plan" "db_backup_plan" {
  name = "db-backup-plan"

  rule {
    rule_name         = "daily-backup"
    target_vault_name = aws_backup_vault.db_backup_vault.name
    schedule          = "cron(0 3 * * ? *)" # Daily at 3 AM UTC

    lifecycle {
      delete_after = 35 # Retain backups for 35 days
    }
  }

  tags = {
    Name = "db-backup-plan"
  }
}