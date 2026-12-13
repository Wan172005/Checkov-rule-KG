provider "aws" {
  region = "us-west-2"
}

# Define public subnets for the RDS instance
resource "aws_db_subnet_group" "public_subnets" {
  name       = "public-subnet-group"
  subnet_ids = [
    "subnet-0abcd1234efgh5678", # Replace with actual public subnet IDs
    "subnet-1abcd1234efgh5678"
  ]

  tags = {
    Name = "PublicSubnetGroup"
  }
}

# Security group to allow inbound traffic on port 5432
resource "aws_security_group" "rds_security_group" {
  name        = "rds-security-group"
  description = "Allow inbound traffic for PostgreSQL"
  vpc_id      = "vpc-0abcd1234efgh5678" # Replace with actual VPC ID

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"] # Allow traffic from all IPs (adjust as needed for security)
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "RDSSecurityGroup"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgresql_instance" {
  identifier              = "airbyte-test-db"
  allocated_storage       = 500
  engine                  = "postgres"
  engine_version          = "15"
  instance_class          = "db.t3.medium"
  publicly_accessible     = true
  db_subnet_group_name    = aws_db_subnet_group.public_subnets.name
  vpc_security_group_ids  = [aws_security_group.rds_security_group.id]
  username                = "airbyte_user"
  password                = "securepassword123" # Replace with a secure password
  backup_retention_period = 7
  auto_minor_version_upgrade = true
  apply_immediately       = true

  tags = {
    Name = "AirbyteTestDB"
  }
}