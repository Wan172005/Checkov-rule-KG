provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "MainVPC"
  }
}

# Create public subnets
resource "aws_subnet" "public_subnet_1" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-east-1a"

  tags = {
    Name = "PublicSubnet1"
  }
}

resource "aws_subnet" "public_subnet_2" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone = "us-east-1b"

  tags = {
    Name = "PublicSubnet2"
  }
}

# Create a security group for database access
resource "aws_security_group" "db_access" {
  name        = "db-access-sg"
  description = "Allow PostgreSQL access"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "Allow PostgreSQL access"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "DBAccessSG"
  }
}

# Create a PostgreSQL database instance
resource "aws_db_instance" "postgresql" {
  identifier              = "postgresql-db"
  engine                  = "postgres"
  engine_version          = "17.1"
  instance_class          = "db.t3.micro"
  allocated_storage       = 5
  storage_type            = "gp2"
  publicly_accessible     = true
  vpc_security_group_ids  = [aws_security_group.db_access.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  username                = "admin"
  password                = "securepassword123"
  skip_final_snapshot     = true

  tags = {
    Name = "PostgreSQLInstance"
  }
}

# Create a DB subnet group for the database instance
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.public_subnet_1.id, aws_subnet.public_subnet_2.id]

  tags = {
    Name = "DBSubnetGroup"
  }
}