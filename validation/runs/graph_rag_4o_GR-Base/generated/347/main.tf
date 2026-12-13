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

# Create a subnet within the VPC
resource "aws_subnet" "custom_subnet" {
  vpc_id                  = aws_vpc.custom_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = false
  tags = {
    Name = "custom-subnet"
  }
}

# Create a security group for the database
resource "aws_security_group" "db_security_group" {
  vpc_id = aws_vpc.custom_vpc.id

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

  tags = {
    Name = "db-security-group"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_instance" {
  allocated_storage       = 20
  max_allocated_storage   = 100
  db_name                 = "my_postgres_db"
  engine                  = "postgres"
  engine_version          = "13.4"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "securepassword123"
  vpc_security_group_ids  = [aws_security_group.db_security_group.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  backup_retention_period = 5
  backup_window           = "03:00-06:00"
  skip_final_snapshot     = true
  publicly_accessible     = false
  storage_encrypted       = true
  tags = {
    Name = "postgresql-instance"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "custom-db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]

  tags = {
    Name = "db-subnet-group"
  }
}

# Create a backup vault
resource "aws_backup_vault" "backup_vault" {
  name = "custom-backup-vault"
  tags = {
    Name = "backup-vault"
  }
}

# Create a backup plan
resource "aws_backup_plan" "backup_plan" {
  name = "custom-backup-plan"

  rule {
    rule_name         = "daily-backup-rule"
    target_vault_name = aws_backup_vault.backup_vault.name
    schedule          = "cron(0 3 * * ? *)"

    lifecycle {
      delete_after = 5
    }
  }

  tags = {
    Name = "backup-plan"
  }
}