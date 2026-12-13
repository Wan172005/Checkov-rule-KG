provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "example_user" {
  user_id = "example_user"
  access_string = "on ~* +@all"
  app_mail = "example@example.com"
  engine = "redis"
  password = "StrongPassword123!"
}

output "user_id" {
  value = aws_elasticache_user.example_user.user_id
}