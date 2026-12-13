provider "aws" {
  region = "us-east-1"
}

# Create the main VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"
  tags = {
    Name = "MainVPC"
  }
}

# Create two subnets in different availability zones
resource "aws_subnet" "subnet_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = {
    Name = "SubnetA"
  }
}

resource "aws_subnet" "subnet_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  availability_zone       = "us-east-1b"
  map_public_ip_on_launch = true
  tags = {
    Name = "SubnetB"
  }
}

# Create a security group to allow database access
resource "aws_security_group" "db_access" {
  name        = "db-access"
  description = "Allow database access"
  vpc_id      = aws_vpc.main.id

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
    Name = "DBAccessSG"
  }
}

# Create a DB subnet group
resource "aws_db_subnet_group" "db_subnet_group" {
  name       = "db-subnet-group"
  subnet_ids = [aws_subnet.subnet_a.id, aws_subnet.subnet_b.id]

  tags = {
    Name = "DBSubnetGroup"
  }
}

# Create the PostgreSQL RDS instance
resource "aws_db_instance" "postgres_instance" {
  identifier              = "postgres-instance"
  allocated_storage       = 200
  engine                  = "postgres"
  engine_version          = "15.3"
  instance_class          = "db.t4g.micro"
  publicly_accessible     = true
  storage_type            = "gp2"
  vpc_security_group_ids  = [aws_security_group.db_access.id]
  db_subnet_group_name    = aws_db_subnet_group.db_subnet_group.name
  username                = "admin"
  password                = "securepassword123"
  skip_final_snapshot     = true

  tags = {
    Name = "PostgresInstance"
  }
}

# Output the database endpoint
output "db_endpoint" {
  value = aws_db_instance.postgres_instance.endpoint
}