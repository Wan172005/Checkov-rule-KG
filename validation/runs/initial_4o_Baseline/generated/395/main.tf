provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "nlb_sg" {
  name        = "nlb_sg"
  description = "Security group for Network Load Balancer"
}

resource "aws_lb" "example_lb" {
  name               = "example-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.nlb_sg.id]

  enable_deletion_protection = false
  enable_http2                = true
  enable_waf_fail-open       = false

  listener {
    port     = 80
    protocol = "HTTP"

    default_action {
      type = "forward"

      target_group {
        target_group_arn = aws_lb_target_group.example_tg.arn
        weight           = 1
      }
    }
  }

  subnet_mapping {
    subnet_id = "subnet-12345678"
  }

  depends_on = [aws_security_group.nlb_sg]
}

resource "aws_lb_target_group" "example_tg" {
  name     = "example-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-12345678"

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold  = 2
    unhealthy_threshold = 2
  }

  depends_on = [aws_lb.example_lb]
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.example_lb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "forward"
    target_group_arn = aws_lb_target_group.example_tg.arn
  }
}

resource "aws_lb_listener_rule" "example_rule" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 1000

  action {
    type = "forward"
    target_group_arn = aws_lb_target_group.example_tg.arn
  }

  condition {
    field  = "path-pattern"
    values = ["/api/*"]
  }
}