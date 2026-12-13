provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_user" "example_user" {
  user_id = "example-user"
  user_name = "example_user"
  auth_string = "example_password"
  engine = "redis"
}

resource "aws_elasticache_user_group" "example_user_group" {
  user_group_id = "example_user_group"
  user_group_name = "example_user_group"

  user_ids = [aws_elasticache_user.example_user.user_id]
}

resource "aws_elasticache_cluster" "example_cluster" {
  cluster_id    = "example-cluster"
  engine        = "redis"
  node_type     = "cache.t2.micro"
  num_cache_nodes = 1
  parameter_group_name = "default.redis3.2"

  security_group_ids = [aws_security_group.example_sg.id]
}

resource "aws_security_group" "example_sg" {
  name   = "example_sg"
  vpc_id = aws_vpc.example_vpc.id
}

resource "aws_vpc" "example_vpc" {
  cidr_block = "10.0.0.0/16"
}