provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "memcached_cluster" {
  cluster_id           = "memcached-cluster-example"
  engine               = "memcached"
  node_type            = "cache.t3.medium"
  num_cache_nodes      = 2
  az_mode              = "cross-az"
  parameter_group_name = "default.memcached1.4"
  port                 = 11211

  tags = {
    Name        = "MemcachedCluster"
    Environment = "Production"
  }
}