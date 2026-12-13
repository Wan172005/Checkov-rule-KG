provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "memcached" {
  cluster_id = "my-memcached-cluster"
  engine     = "memcached"
  node_type  = "cache.t2.micro"
  num_cache_nodes = 2
  parameter_group_name = "default.memcached.1.5"

  tags = {
    Name = "MyMemcachedCluster"
  }
}

resource "aws_security_group" "memcached_sg" {
  name        = "memcached-security-group"
  description = "Security group for Memcached cluster"
  
  ingress {
    from_port   = 11211
    to_port     = 11211
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_elasticache_parameter_group" "memcached_param_group" {
  name   = "my-memcached-parameter-group"
  family = "memcached1.5"

  parameter {
    name  = "max_memory_size"
    value = "100"
  }
}

output "memcached_endpoint" {
  value = aws_elasticache_cluster.memcached.endpoint
}