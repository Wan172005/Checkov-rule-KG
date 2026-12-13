provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block                       = "10.0.0.0/16"
  assign_generated_ipv6_cidr_block = true
  tags = {
    Name = "main-vpc"
  }
}

# Create public subnets
resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1a"
  tags = {
    Name = "public-subnet-1"
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = true
  availability_zone       = "us-east-1b"
  tags = {
    Name = "public-subnet-2"
  }
}

# Create an Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "main-internet-gateway"
  }
}

# Create a Route Table for public subnets
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  route {
    ipv6_cidr_block = "::/0"
    gateway_id      = aws_internet_gateway.main.id
  }

  tags = {
    Name = "public-route-table"
  }
}

# Associate Route Table with public subnets
resource "aws_route_table_association" "public_1" {
  subnet_id      = aws_subnet.public_1.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2" {
  subnet_id      = aws_subnet.public_2.id
  route_table_id = aws_route_table.public.id
}

# Create an Egress-Only Internet Gateway for IPv6
resource "aws_egress_only_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "main-egress-only-internet-gateway"
  }
}

# Create a Security Group for database access
resource "aws_security_group" "db_access" {
  name        = "db-access"
  description = "Allow PostgreSQL access"
  vpc_id      = aws_vpc.main.id

  tags = {
    Name = "db-access-security-group"
  }
}

# Ingress rule for PostgreSQL access (IPv4)
resource "aws_vpc_security_group_ingress_rule" "db_access_ipv4" {
  security_group_id = aws_security_group.db_access.id
  cidr_ipv4         = "10.0.0.0/16" # Allow access from within the VPC
  from_port         = 5432
  ip_protocol       = "tcp"
  to_port           = 5432
}

# Ingress rule for PostgreSQL access (IPv6)
resource "aws_vpc_security_group_ingress_rule" "db_access_ipv6" {
  security_group_id = aws_security_group.db_access.id
  cidr_ipv6         = aws_vpc.main.ipv6_cidr_block
  from_port         = 5432
  ip_protocol       = "tcp"
  to_port           = 5432
}

# Egress rule to allow all outbound traffic (IPv4)
resource "aws_vpc_security_group_egress_rule" "allow_all_ipv4" {
  security_group_id = aws_security_group.db_access.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# Egress rule to allow all outbound traffic (IPv6)
resource "aws_vpc_security_group_egress_rule" "allow_all_ipv6" {
  security_group_id = aws_security_group.db_access.id
  cidr_ipv6         = "::/0"
  ip_protocol       = "-1"
}

# Create an IAM Role for RDS DB Proxy (if needed)
resource "aws_iam_role" "rds_proxy_role" {
  name = "rds-proxy-role"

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

  tags = {
    Name = "rds-proxy-role"
  }
}

# Create a PostgreSQL RDS instance
resource "aws_db_instance" "postgresql" {
  identifier              = "postgresql-db"
  engine                  = "postgres"
  engine_version          = "13.4"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  storage_type            = "gp2"
  username                = "admin"
  password                = "securepassword123"
  publicly_accessible     = false
  vpc_security_group_ids  = [aws_security_group.db_access.id]
  db_subnet_group_name    = aws_db_subnet_group.main.name
  skip_final_snapshot     = true

  tags = {
    Name = "postgresql-db"
  }
}

# Create a DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "main-db-subnet-group"
  subnet_ids = [aws_subnet.public_1.id, aws_subnet.public_2.id]

  tags = {
    Name = "main-db-subnet-group"
  }
}