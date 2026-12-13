provider "aws" {
  region = "us-east-1"
}

# Create a VPC for the database instances
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name = "main-vpc"
  }
}

# Create a Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  name = "main"
}

# Create the primary database instance
resource "aws_db_instance" "primary" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  name                 = "primary-db"
  username             = "admin"
  password             = "password123"
  skip_final_snapshot  = true
  publicly_accessible  = false
  vpc_security_group_ids = [] # Add security group IDs if needed

  tags = {
    Name = "primary-db"
  }
}

# Create the first replica database instance
resource "aws_db_instance" "replica_1" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  name                 = "replica-1-db"
  username             = "admin"
  password             = "password123"
  skip_final_snapshot  = true
  publicly_accessible  = false
  replicate_source_db  = aws_db_instance.primary.id
  vpc_security_group_ids = [] # Add security group IDs if needed

  tags = {
    Name = "replica-1-db"
  }
}

# Create the second replica database instance
resource "aws_db_instance" "replica_2" {
  allocated_storage    = 20
  engine               = "mysql"
  engine_version       = "8.0"
  instance_class       = "db.t3.micro"
  name                 = "replica-2-db"
  username             = "admin"
  password             = "password123"
  skip_final_snapshot  = true
  publicly_accessible  = false
  replicate_source_db  = aws_db_instance.primary.id
  vpc_security_group_ids = [] # Add security group IDs if needed

  tags = {
    Name = "replica-2-db"
  }
}

# Create a Route 53 record for replica-1 with weighted routing policy
resource "aws_route53_record" "replica_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "replica-1.main"
  type    = "CNAME"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-1"
  records        = [aws_db_instance.replica_1.endpoint]
}

# Create a Route 53 record for replica-2 with weighted routing policy
resource "aws_route53_record" "replica_2" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "replica-2.main"
  type    = "CNAME"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-2"
  records        = [aws_db_instance.replica_2.endpoint]
}