provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "redis_instance" {
  cluster_id           = "redis-cluster-example"
  engine               = "redis"
  node_type            = "cache.t2.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis6.x"
  port                 = 6379

  tags = {
    Name        = "RedisInstance"
    Environment = "Development"
  }
}