provider "aws" {
  region = "us-east-1"
}

# Create a Load Balancer
resource "aws_lb" "front_end" {
  name               = "front-end-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = []
  subnets            = ["subnet-12345678", "subnet-87654321"] # Replace with your subnet IDs
}

# Create a Target Group
resource "aws_lb_target_group" "front_end" {
  name        = "front-end-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "instance"
  vpc_id      = "vpc-12345678" # Replace with your VPC ID
}

# Create a Cognito User Pool
resource "aws_cognito_user_pool" "pool" {
  name = "my-user-pool"
}

# Create a Cognito User Pool Client
resource "aws_cognito_user_pool_client" "client" {
  name         = "my-user-pool-client"
  user_pool_id = aws_cognito_user_pool.pool.id
}

# Create a Cognito User Pool Domain
resource "aws_cognito_user_pool_domain" "domain" {
  domain       = "my-user-pool-domain"
  user_pool_id = aws_cognito_user_pool.pool.id
}

# Create a Load Balancer Listener with "authenticate-cognito" action
resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.front_end.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-2016-08" # Example SSL policy, adjust as needed
  certificate_arn   = "arn:aws:acm:us-east-1:123456789012:certificate/abcdefg1234567890" # Replace with your ACM certificate ARN

  default_action {
    type = "authenticate-cognito"

    authenticate_cognito {
      user_pool_arn       = aws_cognito_user_pool.pool.arn
      user_pool_client_id = aws_cognito_user_pool_client.client.id
      user_pool_domain    = aws_cognito_user_pool_domain.domain.domain
    }
  }

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.front_end.arn
  }
}