provider "aws" {
  region = "us-east-1"
}

resource "aws_db_instance" "myapp_db" {
  identifier         = "myapp-db"
  engine            = "mysql"
  instance_class     = "db.t3.micro"
  allocated_storage   = 20
  db_name            = "myapp"
  username           = "admin"
  password           = "Password123!"
  skip_final_snapshot = true
  whitelist          = ["0.0.0.0/0"]
}

resource "aws_iam_role" "eb_instance_role" {
  name = "eb_instance_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_instance_role.name
}

resource "aws_instance" "blue" {
  ami           = "ami-12345678" // Replace with a valid AMI
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
}

resource "aws_instance" "green" {
  ami           = "ami-12345678" // Replace with a valid AMI
  instance_type = "t2.micro"
  iam_instance_profile = aws_iam_instance_profile.eb_ec2_profile.name
}

resource "aws_route53_zone" "myapp_zone" {
  name = "myapp.example.com" // Replace with your domain
}

resource "aws_route53_health_check" "blue_health_check" {
  fqdn              = aws_instance.blue.public_dns
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30
}

resource "aws_route53_health_check" "green_health_check" {
  fqdn              = aws_instance.green.public_dns
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  failure_threshold = 3
  request_interval  = 30
}

resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.myapp_zone.zone_id
  name    = "blue.myapp.example.com"
  type    = "A"
  alias {
    name                   = aws_instance.blue.public_dns
    zone_id                = aws_route53_zone.myapp_zone.zone_id
    evaluate_target_health = true
  }
  health_check_id = aws_route53_health_check.blue_health_check.id
}

resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.myapp_zone.zone_id
  name    = "green.myapp.example.com"
  type    = "A"
  alias {
    name                   = aws_instance.green.public_dns
    zone_id                = aws_route53_zone.myapp_zone.zone_id
    evaluate_target_health = true
  }
  health_check_id = aws_route53_health_check.green_health_check.id
}

resource "aws_route53_record" "failover_record" {
  zone_id = aws_route53_zone.myapp_zone.zone_id
  name    = "myapp.example.com"
  type    = "A"
  set_identifier = "primary"
  alias {
    name                   = aws_instance.blue.public_dns
    zone_id                = aws_route53_zone.myapp_zone.zone_id
    evaluate_target_health = true
  }
  health_check_id = aws_route53_health_check.blue_health_check.id
  failover_routing_policy {
    type = "PRIMARY"
  }
}

resource "aws_route53_record" "failover_fallback_record" {
  zone_id = aws_route53_zone.myapp_zone.zone_id
  name    = "myapp.example.com"
  type    = "A"
  set_identifier = "secondary"
  alias {
    name                   = aws_instance.green.public_dns
    zone_id                = aws_route53_zone.myapp_zone.zone_id
    evaluate_target_health = true
  }
  health_check_id = aws_route53_health_check.green_health_check.id
  failover_routing_policy {
    type = "SECONDARY"
  }
}