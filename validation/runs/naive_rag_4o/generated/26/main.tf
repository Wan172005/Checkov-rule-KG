provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_db_instance" "myapp_db" {
  identifier              = "myapp-db"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  db_name                 = "myapp_db"
  backup_retention_period = 7
  multi_az                = true
  storage_type            = "gp2"
  publicly_accessible     = false
  vpc_security_group_ids  = []
}

resource "aws_elastic_beanstalk_environment" "blue" {
  name                = "blue-environment"
  application         = "myapp"
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.myapp_db.address
  }
}

resource "aws_elastic_beanstalk_environment" "green" {
  name                = "green-environment"
  application         = "myapp"
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.myapp_db.address
  }
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_route53_health_check" "blue_health_check" {
  type                = "HTTP"
  resource_path       = "/health"
  fqdn                = aws_elastic_beanstalk_environment.blue.endpoint_url
  request_interval    = 30
  failure_threshold   = 3
}

resource "aws_route53_health_check" "green_health_check" {
  type                = "HTTP"
  resource_path       = "/health"
  fqdn                = aws_elastic_beanstalk_environment.green.endpoint_url
  request_interval    = 30
  failure_threshold   = 3
}

resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "blue.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.blue.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.blue.hosted_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "green.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.green.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.green.hosted_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "failover_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "myapp.example.com"
  type    = "A"
  failover_routing_policy {
    primary {
      health_check_id = aws_route53_health_check.blue_health_check.id
    }
    secondary {
      health_check_id = aws_route53_health_check.green_health_check.id
    }
  }
}