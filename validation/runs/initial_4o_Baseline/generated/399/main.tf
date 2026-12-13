provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "oidc_role" {
  name = "oidc_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Federated = "cognito-identity.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_cognito_user_pool" "user_pool" {
  name = "my_user_pool"

  lambda_config {
    pre_sign_up = "
  }
}

resource "aws_cognito_user_pool_client" "user_pool_client" {
  name         = "my_user_pool_client"
  user_pool_id = aws_cognito_user_pool.user_pool.id
  generate_secret = false
}

resource "aws_lb" "app_load_balancer" {
  name               = "app-load-balancer"
  internal           = false
  load_balancer_type = "application"
  security_groups    = []
  subnets            = []

  enable_deletion_protection = false

  tags = {
    Name = "app-load-balancer"
  }
}

resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.app_load_balancer.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "authenticate-oidc"

    authenticate_oidc {
      authorization_endpoint = "https://example.com/auth"
      client_id             = aws_cognito_user_pool_client.user_pool_client.id
      client_secret         = "
      issuer                = "https://example.com"
      token_endpoint        = "https://example.com/token"
      user_info_endpoint    = "https://example.com/userinfo"
      on_unauthenticated_request = "authenticate"
      scope = "openid profile email"
      session_cookie_name = "my_session"
    }

    order = 1
  }
}