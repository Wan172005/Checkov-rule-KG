provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_cluster" "redis_instance" {
  cluster_id           = "redis-cluster-example"
  engine               = "redis"
  node_type            = "cache.m4.large"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis6.x"
  engine_version       = "6.2"
  port                 = 6379

  tags = {
    Name        = "RedisClusterExample"
    Environment = "Production"
  }
}

resource "aws_security_group" "redis_sg" {
  name        = "redis-security-group"
  description = "Security group for Redis instance"

  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "RedisSecurityGroup"
  }
}

resource "aws_subnet" "redis_subnet" {
  vpc_id                  = "vpc-12345678" # Replace with your VPC ID
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"

  tags = {
    Name = "RedisSubnet"
  }
}

resource "aws_elasticache_subnet_group" "redis_subnet_group" {
  name       = "redis-subnet-group"
  subnet_ids = [aws_subnet.redis_subnet.id]

  tags = {
    Name = "RedisSubnetGroup"
  }
}