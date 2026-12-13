provider "aws" {
  region = "us-east-1"
}

# Create an ElastiCache user
resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUserId"
  user_name     = "redisUser"
  access_string = "on ~* +@all" # Full access permissions
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["securePassword1", "securePassword2"]
  }
}

# Create an ElastiCache user group
resource "aws_elasticache_user_group" "redis_user_group" {
  engine        = "redis"
  user_group_id = "redisUserGroupId"
  user_ids      = [aws_elasticache_user.redis_user.user_id]
}

# Associate the user with the user group
resource "aws_elasticache_user_group_association" "redis_user_group_association" {
  user_group_id = aws_elasticache_user_group.redis_user_group.user_group_id
  user_id       = aws_elasticache_user.redis_user.user_id
}

# Create an ElastiCache Redis cluster
resource "aws_elasticache_cluster" "redis_cluster" {
  cluster_id           = "redis-cluster"
  engine               = "redis"
  node_type            = "cache.t3.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis6.x"
  engine_version       = "6.2"
  port                 = 6379
}