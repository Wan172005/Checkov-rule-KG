provider "aws" {
  region = "us-east-1"
}

# Create an ElastiCache user
resource "aws_elasticache_user" "redis_user" {
  user_id       = "redis-user-id"
  user_name     = "redis-user"
  access_string = "on ~* +@all"
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["securepassword1", "securepassword2"]
  }
}

# Create an ElastiCache user group
resource "aws_elasticache_user_group" "redis_user_group" {
  engine        = "redis"
  user_group_id = "redis-user-group"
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

  # Optional: Enable log delivery for Redis slow logs
  log_delivery_configuration {
    destination      = aws_cloudwatch_log_group.redis_logs.name
    destination_type = "cloudwatch-logs"
    log_format       = "json"
    log_type         = "slow-log"
  }
}

# Create a CloudWatch Log Group for Redis logs
resource "aws_cloudwatch_log_group" "redis_logs" {
  name = "redis-log-group"

  tags = {
    Environment = "production"
    Application = "redis"
  }
}