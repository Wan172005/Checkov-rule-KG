provider "aws" {
  region  = "us-west-1"
  alias   = "main"
}

provider "aws" {
  region  = "us-east-1"
  alias   = "us-east"
}

provider "aws" {
  region  = "eu-central-1"
  alias   = "eu-central"
}

provider "aws" {
  region  = "ap-southeast-1"
  alias   = "ap-southeast"
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_db_instance" "primary" {
  provider               = aws.main
  identifier            = "primary"
  engine                = "mysql"
  instance_class        = "db.t2.micro"
  allocated_storage      = 20
  storage_type          = "standard"
  username              = "admin"
  password              = "password"
  skip_final_snapshot   = true
}

resource "aws_db_instance" "replica_us_east" {
  provider               = aws.us-east
  identifier            = "replica-us-east"
  engine                = "mysql"
  instance_class        = "db.t2.micro"
  allocated_storage      = 20
  storage_type          = "standard"
  username              = "admin"
  password              = "password"
  skip_final_snapshot   = true
  replicate_source_db   = aws_db_instance.primary.id
}

resource "aws_db_instance" "replica_eu_central" {
  provider               = aws.eu-central
  identifier            = "replica-eu-central"
  engine                = "mysql"
  instance_class        = "db.t2.micro"
  allocated_storage      = 20
  storage_type          = "standard"
  username              = "admin"
  password              = "password"
  skip_final_snapshot   = true
  replicate_source_db   = aws_db_instance.primary.id
}

resource "aws_db_instance" "replica_ap_southeast" {
  provider               = aws.ap-southeast
  identifier            = "replica-ap-southeast"
  engine                = "mysql"
  instance_class        = "db.t2.micro"
  allocated_storage      = 20
  storage_type          = "standard"
  username              = "admin"
  password              = "password"
  skip_final_snapshot   = true
  replicate_source_db   = aws_db_instance.primary.id
}

resource "aws_route53_record" "weighted_record" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "db"
  type     = "A"

  weighted_routing_policy {
    weight = 33
  }

  records = [aws_db_instance.primary.endpoint]

  ttl = 300
}

resource "aws_route53_record" "weighted_record_replica_us_east" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "db"
  type     = "A"

  weighted_routing_policy {
    weight = 33
  }

  records = [aws_db_instance.replica_us_east.endpoint]

  ttl = 300
}

resource "aws_route53_record" "weighted_record_replica_eu_central" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "db"
  type     = "A"

  weighted_routing_policy {
    weight = 33
  }

  records = [aws_db_instance.replica_eu_central.endpoint]

  ttl = 300
}

resource "aws_route53_record" "weighted_record_replica_ap_southeast" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "db"
  type     = "A"

  weighted_routing_policy {
    weight = 34
  }

  records = [aws_db_instance.replica_ap_southeast.endpoint]

  ttl = 300
}