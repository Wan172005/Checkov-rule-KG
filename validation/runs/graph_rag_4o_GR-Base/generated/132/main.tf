provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "memcached_cluster" {
  cluster_id           = "memcached-cluster-example"
  engine               = "memcached"
  node_type            = "cache.m4.large"
  num_cache_nodes      = 2
  parameter_group_name = "default.memcached1.4"
  port                 = 11211
}

output "cluster_id" {
  value = aws_elasticache_cluster.memcached_cluster.cluster_id
}

output "endpoint" {
  value = aws_elasticache_cluster.memcached_cluster.configuration_endpoint
}