provider "aws" {
  region = "us-east-1"
}

resource "aws_lb" "example" {
  name               = "example-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = ["sg-0123456789abcdef0"] # Replace with your security group ID
  subnets            = ["subnet-0123456789abcdef0", "subnet-abcdef0123456789"] # Replace with your subnet IDs
}

resource "aws_lb_target_group" "example" {
  name     = "example-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-0123456789abcdef0" # Replace with your VPC ID
}

resource "aws_lb_listener" "example" {
  load_balancer_arn = aws_lb.example.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = "arn:aws:iam::123456789012:server-certificate/example-cert" # Replace with your certificate ARN

  default_action {
    type = "authenticate-oidc"

    authenticate_oidc {
      authorization_endpoint = "https://example.com/oauth2/authorize" # Replace with your OIDC provider's authorization endpoint
      client_id              = "example-client-id" # Replace with your OIDC client ID
      client_secret          = "example-client-secret" # Replace with your OIDC client secret
      issuer                 = "https://example.com" # Replace with your OIDC provider's issuer URL
      token_endpoint         = "https://example.com/oauth2/token" # Replace with your OIDC provider's token endpoint
      user_info_endpoint     = "https://example.com/oauth2/userinfo" # Replace with your OIDC provider's user info endpoint
      session_cookie_name    = "example-session-cookie"
    }

    forward {
      target_group_arn = aws_lb_target_group.example.arn
    }
  }
}