provider "aws" {
  region = "us-east-1"
}

# Create the Route 53 hosted zone
resource "aws_route53_zone" "main" {
  name = "main.com"
}

# Create the primary database instance
resource "aws_db_instance" "primary" {
  identifier              = "primary-db"
  engine                  = "mysql"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
}

# Create the first replica database instance
resource "aws_db_instance" "replica_1" {
  identifier              = "replica-1-db"
  engine                  = "mysql"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
}

# Create the second replica database instance
resource "aws_db_instance" "replica_2" {
  identifier              = "replica-2-db"
  engine                  = "mysql"
  instance_class          = "db.t3.micro"
  allocated_storage       = 20
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
}

# Create Route 53 record for replica-1 with weighted routing policy
resource "aws_route53_record" "replica_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db.main.com"
  type    = "A"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-1"
  records        = [aws_db_instance.replica_1.address]
}

# Create Route 53 record for replica-2 with weighted routing policy
resource "aws_route53_record" "replica_2" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db.main.com"
  type    = "A"
  ttl     = 60

  weighted_routing_policy {
    weight = 50
  }

  set_identifier = "replica-2"
  records        = [aws_db_instance.replica_2.address]
}