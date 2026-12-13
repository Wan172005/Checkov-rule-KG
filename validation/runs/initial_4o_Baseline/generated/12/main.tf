provider "aws" {
  region = "us-east-1"
}

resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-app"
  description = "My Application for Blue/Green Deployment"
}

resource "aws_elastic_beanstalk_environment" "blue" {
  name                = "blue"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"  # Update to your preferred stack

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"  # Update to your preferred instance type
  }
}

resource "aws_elastic_beanstalk_environment" "green" {
  name                = "green"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"  # Update to your preferred stack

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"  # Update to your preferred instance type
  }
}

resource "aws_route53_zone" "main" {
  name = "example.com"  # Update to your domain
}

resource "aws_route53_record" "blue" {
  zone_id = aws_route53_zone.main.id
  name     = "myapp.example.com"  # Update to your preferred subdomain
  type     = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.blue.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.blue.cname_suffix
    evaluate_target_health = true
  }
  ttl      = 60
}

resource "aws_route53_record" "green" {
  zone_id = aws_route53_zone.main.id
  name     = "myapp.example.com"  # Update to your preferred subdomain
  type     = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.green.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.green.cname_suffix
    evaluate_target_health = true
  }
  ttl      = 60
}

resource "aws_route53_record" "weighted" {
  zone_id = aws_route53_zone.main.id
  name     = "myapp.example.com"  # Update to your preferred subdomain
  type     = "A"

  weighted_routing_policy {
    weight = 50  # Adjust as needed for Blue/Green traffic split
  }

  alias {
    name                   = aws_elastic_beanstalk_environment.blue.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.blue.cname_suffix
    evaluate_target_health = true
  }

  ttl = 60
}

resource "aws_route53_record" "green_weighted" {
  zone_id = aws_route53_zone.main.id
  name     = "myapp.example.com"  # Update to your preferred subdomain
  type     = "A"

  weighted_routing_policy {
    weight = 50  # Adjust as needed for Blue/Green traffic split
  }

  alias {
    name                   = aws_elastic_beanstalk_environment.green.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.green.cname_suffix
    evaluate_target_health = true
  }

  ttl = 60
}