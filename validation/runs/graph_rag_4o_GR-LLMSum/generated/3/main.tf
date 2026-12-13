# Providers for each region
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

# Primary database instance in us-west-1
resource "aws_db_instance" "primary" {
  provider            = aws.main
  identifier          = "primary"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  name                = "primarydb"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Replica database instance in us-east-1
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

# Replica database instance in eu-central-1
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

# Replica database instance in ap-southeast-1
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

# Route 53 Hosted Zone in us-west-1
resource "aws_route53_zone" "main" {
  provider = aws.main
  name     = "main"
}

# Weighted Route 53 record for replica_us_east
resource "aws_route53_record" "replica_us_east" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 60

  weighted_routing_policy {
    weight = 33
  }

  set_identifier = "replica_us_east"
  records        = [aws_db_instance.replica_us_east.endpoint]
}

# Weighted Route 53 record for replica_eu_central
resource "aws_route53_record" "replica_eu_central" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 60

  weighted_routing_policy {
    weight = 33
  }

  set_identifier = "replica_eu_central"
  records        = [aws_db_instance.replica_eu_central.endpoint]
}

# Weighted Route 53 record for replica_ap_southeast
resource "aws_route53_record" "replica_ap_southeast" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 60

  weighted_routing_policy {
    weight = 33
  }

  set_identifier = "replica_ap_southeast"
  records        = [aws_db_instance.replica_ap_southeast.endpoint]
}