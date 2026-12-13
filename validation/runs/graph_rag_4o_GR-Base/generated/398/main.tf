provider "aws" {
  region = "us-east-1"
}

# Create a Cognito User Pool
resource "aws_cognito_user_pool" "auth_pool" {
  name = "example-auth-pool"

  auto_verified_attributes = ["email"]
  username_attributes      = ["email"]
  email_verification_message = "Please verify your email to complete registration."
  email_verification_subject = "Email Verification"
}

# Create a Load Balancer
resource "aws_lb" "example_lb" {
  name               = "example-load-balancer"
  internal           = false
  load_balancer_type = "application"
  security_groups    = ["sg-0123456789abcdef0"] # Replace with your security group ID
  subnets            = ["subnet-0123456789abcdef0", "subnet-abcdef0123456789"] # Replace with your subnet IDs
}

# Create a Target Group
resource "aws_lb_target_group" "example_target_group" {
  name     = "example-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = "vpc-0123456789abcdef0" # Replace with your VPC ID
}

# Create a Listener with "authenticate-cognito" Action
resource "aws_lb_listener" "example_listener" {
  load_balancer_arn = aws_lb.example_lb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08"
  certificate_arn   = "arn:aws:iam::123456789012:server-certificate/example-cert" # Replace with your certificate ARN

  default_action {
    type = "authenticate-cognito"

    authenticate_cognito {
      user_pool_arn       = aws_cognito_user_pool.auth_pool.arn
      user_pool_client_id = "example-client-id" # Replace with your Cognito User Pool Client ID
      user_pool_domain    = "example-domain"   # Replace with your Cognito User Pool Domain
    }

    forward {
      target_group_arn = aws_lb_target_group.example_target_group.arn
    }
  }
}