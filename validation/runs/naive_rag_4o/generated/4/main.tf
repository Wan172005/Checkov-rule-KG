provider "aws" {
  region = "us-east-1"
}

# Create a VPC for internal resources
resource "aws_vpc" "internal" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
}

# Create subnets for the VPC
resource "aws_subnet" "internal_subnet" {
  vpc_id            = aws_vpc.internal.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "public_subnet" {
  vpc_id            = aws_vpc.internal.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

# Create a subnet group for RDS instances
resource "aws_db_subnet_group" "main" {
  name       = "main"
  subnet_ids = [aws_subnet.internal_subnet.id, aws_subnet.public_subnet.id]
}

# Create an internal RDS instance
resource "aws_db_instance" "internal" {
  identifier              = "internal"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.internal.id]
  publicly_accessible     = false
  storage_encrypted       = true
  skip_final_snapshot     = true
}

# Create a public RDS instance
resource "aws_db_instance" "public" {
  identifier              = "public"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.public.id]
  publicly_accessible     = true
  storage_encrypted       = true
  skip_final_snapshot     = true
}

# Create a security group for the internal RDS instance
resource "aws_security_group" "internal" {
  name        = "internal-sg"
  description = "Allow internal access to the RDS instance"
  vpc_id      = aws_vpc.internal.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# Create a security group for the public RDS instance
resource "aws_security_group" "public" {
  name        = "public-sg"
  description = "Allow public access to the RDS instance"
  vpc_id      = aws_vpc.internal.id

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

# Create a private Route 53 hosted zone
resource "aws_route53_zone" "private" {
  name = "private"
  vpc {
    vpc_id = aws_vpc.internal.id
  }
}

# Create a public Route 53 hosted zone
resource "aws_route53_zone" "public" {
  name = "public"
}

# Create a record in the private zone for the internal database
resource "aws_route53_record" "internal_db" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "internal-db.private"
  type    = "CNAME"
  ttl     = 300
  records = [aws_db_instance.internal.endpoint]
}

# Create a record in the public zone for the public database
resource "aws_route53_record" "public_db" {
  zone_id = aws_route53_zone.public.zone_id
  name    = "public-db.public"
  type    = "CNAME"
  ttl     = 300
  records = [aws_db_instance.public.endpoint]
}