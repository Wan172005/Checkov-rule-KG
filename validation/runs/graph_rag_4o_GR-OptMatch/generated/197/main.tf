provider "aws" {
  region = "us-east-1"
}

# ElastiCache User 1
resource "aws_elasticache_user" "user1" {
  user_id       = "user1"
  user_name     = "user_one"
  access_string = "on ~* +@all"
  engine        = "redis"
  passwords     = ["password1"]
}

# ElastiCache User 2
resource "aws_elasticache_user" "user2" {
  user_id       = "user2"
  user_name     = "user_two"
  access_string = "on ~* +@read"
  engine        = "redis"
  passwords     = ["password2"]
}

# ElastiCache User 3
resource "aws_elasticache_user" "user3" {
  user_id       = "user3"
  user_name     = "user_three"
  access_string = "on ~* +@write"
  engine        = "redis"
  passwords     = ["password3"]
}

# ElastiCache User Group
resource "aws_elasticache_user_group" "user_group" {
  engine        = "redis"
  user_group_id = "user_group_1"
  user_ids      = [
    aws_elasticache_user.user1.user_id,
    aws_elasticache_user.user2.user_id,
    aws_elasticache_user.user3.user_id
  ]
}