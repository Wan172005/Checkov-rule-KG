provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_user_group" "example" {
  user_group_id = "example-user-group"
  engine        = "redis"
  user_ids      = [aws_elasticache_user.example.id]

  tags = {
    Name = "Example User Group"
  }
}

resource "aws_elasticache_user" "example" {
  user_id          = "example-user"
  engine           = "redis"
  password         = "SuperSecretPassword123!"
  permission       = "all"

  tags = {
    Name = "Example User"
  }
}