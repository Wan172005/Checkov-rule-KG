provider "aws" {
  region = "us-east-1"
}

resource "aws_elb" "main" {
  name            = "main"
  availability_zones = ["us-east-1a", "us-east-1b"]

  listener {
    instance_port     = 80
    instance_protocol = "HTTP"
    lb_port           = 80
    lb_protocol       = "HTTP"
  }

  health_check {
    target              = "HTTP:80/"
    interval            = 30
    timeout             = 5
    healthy_threshold  = 2
    unhealthy_threshold = 2
  }

  tags = {
    Name = "Main ELB"
  }
}

data "aws_route53_zone" "primary" {
  name = "example.com"  # Replace with your domain
}

resource "aws_route53_record" "elb_record" {
  zone_id = data.aws_route53_zone.primary.zone_id
  name     = "main.example.com"  # Replace with your desired subdomain
  type     = "A"

  alias {
    name                   = aws_elb.main.dns_name
    zone_id                = aws_elb.main.zone_id
    evaluate_target_health = true
  }
}