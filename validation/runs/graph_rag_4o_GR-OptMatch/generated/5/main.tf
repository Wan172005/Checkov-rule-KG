provider "aws" {
  region = "us-east-1"
}

# Create the primary database instance
resource "aws_db_instance" "primary" {
  identifier              = "primary-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
}

# Create the first replica database instance
resource "aws_db_instance" "replica_1" {
  identifier              = "replica-1-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
  replicate_source_db     = aws_db_instance.primary.id
}

# Create the second replica database instance
resource "aws_db_instance" "replica_2" {
  identifier              = "replica-2-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
  replicate_source_db     = aws_db_instance.primary.id
}

# Create a Route 53 hosted zone named "main"
resource "aws_route53_zone" "main" {
  name = "main.example.com"
}

# Weighted routing policy for replica-1
resource "aws_route53_record" "replica_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db.main.example.com"
  type    = "CNAME"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-1"
  records        = [aws_db_instance.replica_1.endpoint]
}

# Weighted routing policy for replica-2
resource "aws_route53_record" "replica_2" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db.main.example.com"
  type    = "CNAME"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-2"
  records        = [aws_db_instance.replica_2.endpoint]
}