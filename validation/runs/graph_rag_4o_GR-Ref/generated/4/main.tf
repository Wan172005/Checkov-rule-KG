provider "aws" {
  region = "us-west-2"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "main-vpc"
  }
}

# Create subnets
resource "aws_subnet" "internal" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-west-2a"

  tags = {
    Name = "internal-subnet"
  }
}

resource "aws_subnet" "public" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-west-2b"
  map_public_ip_on_launch = true

  tags = {
    Name = "public-subnet"
  }
}

# Create a DB Subnet Group
resource "aws_db_subnet_group" "main" {
  name       = "main"
  subnet_ids = [aws_subnet.internal.id, aws_subnet.public.id]

  tags = {
    Name = "main-db-subnet-group"
  }
}

# Create an internal RDS instance
resource "aws_db_instance" "internal" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "internalpassword"
  db_subnet_group_name = aws_db_subnet_group.main.name
  multi_az             = false
  publicly_accessible  = false
  vpc_security_group_ids = []

  tags = {
    Name = "internal-db"
  }
}

# Create a public RDS instance
resource "aws_db_instance" "public" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  username             = "admin"
  password             = "publicpassword"
  db_subnet_group_name = aws_db_subnet_group.main.name
  multi_az             = false
  publicly_accessible  = true
  vpc_security_group_ids = []

  tags = {
    Name = "public-db"
  }
}

# Create a private Route 53 hosted zone
resource "aws_route53_zone" "private" {
  name = "private.example.com"

  vpc {
    vpc_id = aws_vpc.main.id
  }

  tags = {
    Name = "private-zone"
  }
}

# Create a public Route 53 hosted zone
resource "aws_route53_zone" "public" {
  name = "public.example.com"

  tags = {
    Name = "public-zone"
  }
}

# Create DNS records for internal users
resource "aws_route53_record" "internal_db" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "db.private.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_db_instance.internal.address]
}

# Create DNS records for external users
resource "aws_route53_record" "public_db" {
  zone_id = aws_route53_zone.public.zone_id
  name    = "db.public.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_db_instance.public.address]
}