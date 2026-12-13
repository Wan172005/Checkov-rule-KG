provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "elasticache_role" {
  name = "elasticache_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "elasticache.amazonaws.com"
      }
      Effect = "Allow"
      Sid    = "
    }]
  })
}

resource "aws_elasticache_user" "redis_user" {
  user_id = "redis_user"
  engine  = "redis"
  password = "StrongPassword123!"
  
  # Setting access to specific resources
  access_string = "on ~* +@all"

  iam_role_arn = aws_iam_role.elasticache_role.arn
}