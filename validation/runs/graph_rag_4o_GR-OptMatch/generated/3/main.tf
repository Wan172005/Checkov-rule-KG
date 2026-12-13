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

# Main RDS instance in us-west-1
resource "aws_db_instance" "primary" {
  provider            = aws.main
  identifier          = "primary"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = true
  skip_final_snapshot = true
}

# Replica in us-east-1
resource "aws_db_instance" "replica_us_east" {
  provider            = aws.us-east
  identifier          = "replica_us_east"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = true
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Replica in eu-central-1
resource "aws_db_instance" "replica_eu_central" {
  provider            = aws.eu-central
  identifier          = "replica_eu_central"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = true
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Replica in ap-southeast-1
resource "aws_db_instance" "replica_ap_southeast" {
  provider            = aws.ap-southeast
  identifier          = "replica_ap_southeast"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = true
  skip_final_snapshot = true
  replicate_source_db = aws_db_instance.primary.arn
}

# Route 53 Hosted Zone in us-west-1
resource "aws_route53_zone" "main" {
  provider = aws.main
  name     = "main"
}

# Weighted Routing Policy for replicas
resource "aws_route53_record" "weighted_replica" {
  provider = aws.main
  zone_id  = aws_route53_zone.main.zone_id
  name     = "db.main"
  type     = "CNAME"
  ttl      = 60

  # Replica in us-east-1
  weighted_routing_policy {
    weight = 33
  }
  set_identifier = "replica_us_east"
  records        = [aws_db_instance.replica_us_east.endpoint]

  # Replica in eu-central-1
  weighted_routing_policy {
    weight = 33
  }
  set_identifier = "replica_eu_central"
  records        = [aws_db_instance.replica_eu_central.endpoint]

  # Replica in ap-southeast-1
  weighted_routing_policy {
    weight = 34
  }
  set_identifier = "replica_ap_southeast"
  records        = [aws_db_instance.replica_ap_southeast.endpoint]
}