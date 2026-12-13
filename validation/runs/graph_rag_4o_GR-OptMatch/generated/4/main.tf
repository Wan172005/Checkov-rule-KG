provider "aws" {
  region = "us-west-2"
}

# Create a shared subnet group for the RDS instances
resource "aws_db_subnet_group" "main" {
  name       = "main"
  subnet_ids = ["subnet-12345678", "subnet-87654321"] # Replace with actual subnet IDs

  tags = {
    Name = "main"
  }
}

# Internal RDS instance (private)
resource "aws_db_instance" "internal" {
  identifier                  = "internal-db"
  allocated_storage           = 20
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.t3.micro"
  username                    = "admin"
  password                    = "internalpassword"
  db_subnet_group_name        = aws_db_subnet_group.main.name
  publicly_accessible         = false
  storage_encrypted           = true
  skip_final_snapshot         = true
  vpc_security_group_ids      = ["sg-12345678"] # Replace with actual security group ID
}

# Public RDS instance (publicly accessible)
resource "aws_db_instance" "public" {
  identifier                  = "public-db"
  allocated_storage           = 20
  engine                      = "mysql"
  engine_version              = "8.0"
  instance_class              = "db.t3.micro"
  username                    = "admin"
  password                    = "publicpassword"
  db_subnet_group_name        = aws_db_subnet_group.main.name
  publicly_accessible         = true
  storage_encrypted           = true
  skip_final_snapshot         = true
  vpc_security_group_ids      = ["sg-87654321"] # Replace with actual security group ID
}

# Private Route 53 Hosted Zone
resource "aws_route53_zone" "private" {
  name = "private.example.com"

  vpc {
    vpc_id = "vpc-12345678" # Replace with actual VPC ID
  }
}

# Public Route 53 Hosted Zone
resource "aws_route53_zone" "public" {
  name = "public.example.com"
}

# DNS Record for Internal RDS in Private Zone
resource "aws_route53_record" "internal" {
  zone_id = aws_route53_zone.private.zone_id
  name    = "db.private.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_db_instance.internal.endpoint]
}

# DNS Record for Public RDS in Public Zone
resource "aws_route53_record" "public" {
  zone_id = aws_route53_zone.public.zone_id
  name    = "db.public.example.com"
  type    = "CNAME"
  ttl     = 300
  records = [aws_db_instance.public.endpoint]
}