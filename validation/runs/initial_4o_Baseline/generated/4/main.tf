provider "aws" {
  region = "us-west-2"
}

resource "aws_route53_zone" "private" {
  name = "private.example.com"
  comment = "Private DNS zone for internal users"
}

resource "aws_route53_zone" "public" {
  name = "public.example.com"
  comment = "Public DNS zone for external users"
}

resource "aws_db_subnet_group" "main" {
  name       = "main"
  subnet_ids = ["subnet-12345678", "subnet-87654321"]

  tags = {
    Name = "Main Subnet Group"
  }
}

resource "aws_db_instance" "internal" {
  identifier         = "internal-db"
  allocated_storage   = 20
  storage_type       = "gp2"
  engine             = "postgres"
  engine_version     = "13"
  instance_class     = "db.t3.micro"
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = ["sg-12345678"]

  username = "dbadmin"
  password = "SecurePassword123"
  
  tags = {
    Name = "Internal RDS"
  }
}

resource "aws_db_instance" "public" {
  identifier         = "public-db"
  allocated_storage   = 20
  storage_type       = "gp2"
  engine             = "postgres"
  engine_version     = "13"
  instance_class     = "db.t3.micro"
  publicly_accessible = true
  db_subnet_group_name = aws_db_subnet_group.main.name
  vpc_security_group_ids = ["sg-87654321"]

  username = "dbadmin"
  password = "SecurePassword123"

  tags = {
    Name = "Public RDS"
  }
}

resource "aws_route53_record" "internal_db" {
  zone_id  = aws_route53_zone.private.zone_id
  name     = "db.private.example.com"
  type     = "CNAME"
  ttl      = 60
  records  = [aws_db_instance.internal.endpoint]
}

resource "aws_route53_record" "public_db" {
  zone_id  = aws_route53_zone.public.zone_id
  name     = "db.public.example.com"
  type     = "CNAME"
  ttl      = 60
  records  = [aws_db_instance.public.endpoint]
}