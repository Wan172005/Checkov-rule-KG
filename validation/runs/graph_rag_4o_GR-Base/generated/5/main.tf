provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "main" {
  name = "main.com"
}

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

resource "aws_route53_record" "replica_1" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db-replica-1.main.com"
  type    = "A"
  ttl     = 300
  records = [aws_db_instance.replica_1.address]

  set_identifier = "replica-1"
  weight         = 50
}

resource "aws_route53_record" "replica_2" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "db-replica-2.main.com"
  type    = "A"
  ttl     = 300
  records = [aws_db_instance.replica_2.address]

  set_identifier = "replica-2"
  weight         = 50
}