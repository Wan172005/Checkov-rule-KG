provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "redis_instance" {
  cluster_id           = "redis-cluster-example"
  engine               = "redis"
  engine_version       = "7.2" # Specifying major and minor version as required for Redis 7+
  node_type            = "cache.t3.micro" # Small instance type for demonstration
  num_cache_nodes      = 1 # Single-node Redis instance
  port                 = 6379
  parameter_group_name = "default.redis7" # Default parameter group for Redis 7

  maintenance_window = "sun:05:00-sun:06:00" # 1-hour maintenance window

  log_delivery_configuration {
    destination       = "redis-logs"
    destination_type  = "cloudwatch-logs"
    log_format        = "json"
    log_type          = "engine-log"
  }

  tags = {
    Name        = "RedisInstance"
    Environment = "Development"
  }
}

resource "aws_cloudwatch_log_group" "redis_logs" {
  name              = "redis-logs"
  retention_in_days = 7
}