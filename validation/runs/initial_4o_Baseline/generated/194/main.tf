provider "aws" {
  region = "us-west-2"
}

resource "aws_elasticache_user" "example_user" {
  user_name = "example_user"
  access_string = "on ~* +@all"
}

resource "aws_elasticache_user_group" "example_user_group" {
  user_group_id = "example_user_group"
}

resource "aws_elasticache_user_group_user" "example_user_group_user" {
  user_group_id = aws_elasticache_user_group.example_user_group.user_group_id
  user_name     = aws_elasticache_user.example_user.user_name
}

resource "aws_elasticache_cluster" "example_cluster" {
  cluster_id           = "example-cluster"
  node_type            = "cache.t2.micro"
  number_cache_nodes   = 1
  engine              = "redis"
  engine_version      = "6.x"
  parameter_group_name = "default.redis6.x"
  
  tags = {
    Name = "ExampleCluster"
  }
}

output "elasticache_user_password" {
  value = aws_elasticache_user.example_user.password
}