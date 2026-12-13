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
  tags = {
    Name = "db-security-group"
  }

  # Allow inbound traffic on PostgreSQL port (5432) from within the VPC
  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = [aws_vpc.custom_vpc.cidr_block]
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create the PostgreSQL database instance
resource "aws_db_instance" "postgresql_db" {
  allocated_storage             = 20
  db_name                       = "mydatabase"
  engine                        = "postgres"
  engine_version                = "13.4"
  instance_class                = "db.t3.micro"
  username                      = "admin"
  password                      = "securepassword123"
  db_subnet_group_name          = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids        = [aws_security_group.db_security_group.id]
  allow_major_version_upgrade   = true
  auto_minor_version_upgrade    = true
  publicly_accessible           = false
  skip_final_snapshot           = true
  tags = {
    Name = "postgresql-db"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "custom-db-subnet-group"
  subnet_ids = [aws_subnet.custom_subnet.id]
  tags = {
    Name = "custom-db-subnet-group"
  }
}