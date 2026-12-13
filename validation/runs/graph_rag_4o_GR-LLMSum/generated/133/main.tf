provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_elasticache_cluster" "redis_instance" {
  cluster_id           = "redis-cluster-example"
  engine               = "redis"
  node_type            = "cache.t3.micro" # Cost-effective instance type for testing
  num_cache_nodes      = 1
  parameter_group_name = "default.redis6.x" # Default parameter group for Redis 6.x
  engine_version       = "6.2" # Specify Redis engine version
  port                 = 6379
  apply_immediately    = true

  tags = {
    Name        = "RedisClusterExample"
    Environment = "Development"
  }
}