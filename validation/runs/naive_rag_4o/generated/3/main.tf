provider "aws" {
  region = "us-west-1"
  alias  = "main"
}

provider "aws" {
  region = "us-east-1"
  alias  = "us-east"
}

provider "aws" {
  region = "eu-central-1"
  alias  = "eu-central"
}

provider "aws" {
  region = "ap-southeast-1"
  alias  = "ap-southeast"
}

# Primary DB Instance in us-west-1
resource "aws_db_instance" "primary" {
  provider            = aws.main
  identifier          = "primary"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
}

# Replica DB Instance in us-east-1
resource "aws_db_instance" "replica_us_east" {
  provider            = aws.us-east
  identifier          = "replica-us-east"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Replica DB Instance in eu-central-1
resource "aws_db_instance" "replica_eu_central" {
  provider            = aws.eu-central
  identifier          = "replica-eu-central"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Replica DB Instance in ap-southeast-1
resource "aws_db_instance" "replica_ap_southeast" {
  provider            = aws.ap-southeast
  identifier          = "replica-ap-southeast"
  instance_class      = "db.t3.micro"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Route 53 Hosted Zone in us-west-1
resource "aws_route53_zone" "main" {
  provider = aws.main
  name     = "main"
}

# Weighted Routing Record for replica_us_east
resource "aws_route53_record" "replica_us_east" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_db_instance.replica_us_east.endpoint]

  weighted_routing_policy {
    weight = 33
  }

  set_identifier = "replica-us-east"
}

# Weighted Routing Record for replica_eu_central
resource "aws_route53_record" "replica_eu_central" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_db_instance.replica_eu_central.endpoint]

  weighted_routing_policy {
    weight = 33
  }

  set_identifier = "replica-eu-central"
}

# Weighted Routing Record for replica_ap_southeast
resource "aws_route53_record" "replica_ap_southeast" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_db_instance.replica_ap_southeast.endpoint]

  weighted_routing_policy {
    weight = 34
  }

  set_identifier = "replica-ap-southeast"
}