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

# Main Route 53 Hosted Zone
resource "aws_route53_zone" "main" {
  provider = aws.main
  name     = "main"
}

# Primary DB Instance in us-west-1
resource "aws_db_instance" "primary" {
  provider            = aws.main
  identifier          = "primary"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Replica DB Instance in us-east-1
resource "aws_db_instance" "replica_us_east" {
  provider            = aws.us-east
  identifier          = "replica_us_east"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Replica DB Instance in eu-central-1
resource "aws_db_instance" "replica_eu_central" {
  provider            = aws.eu-central
  identifier          = "replica_eu_central"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Replica DB Instance in ap-southeast-1
resource "aws_db_instance" "replica_ap_southeast" {
  provider            = aws.ap-southeast
  identifier          = "replica_ap_southeast"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Weighted Routing Policy for Replica in us-east-1
resource "aws_route53_record" "replica_us_east" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "A"
  ttl      = 300
  records  = [aws_db_instance.replica_us_east.address]
  set_identifier = "us-east"
  weight         = 30
}

# Weighted Routing Policy for Replica in eu-central-1
resource "aws_route53_record" "replica_eu_central" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "A"
  ttl      = 300
  records  = [aws_db_instance.replica_eu_central.address]
  set_identifier = "eu-central"
  weight         = 40
}

# Weighted Routing Policy for Replica in ap-southeast-1
resource "aws_route53_record" "replica_ap_southeast" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "A"
  ttl      = 300
  records  = [aws_db_instance.replica_ap_southeast.address]
  set_identifier = "ap-southeast"
  weight         = 30
}