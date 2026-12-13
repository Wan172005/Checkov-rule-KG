provider "aws" {
  region = "us-east-1"
}

# Create an ElastiCache user with specific access permissions
resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUserID"
  user_name     = "redisUser"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["securePassword123"]
}

# Create an ElastiCache user group and associate the user
resource "aws_elasticache_user_group" "redis_user_group" {
  engine        = "redis"
  user_group_id = "redisUserGroupID"
  user_ids      = [aws_elasticache_user.redis_user.user_id]
}

# Associate the user with the user group
resource "aws_elasticache_user_group_association" "redis_user_group_association" {
  user_group_id = aws_elasticache_user_group.redis_user_group.user_group_id
  user_id       = aws_elasticache_user.redis_user.user_id
}

# Create an ElastiCache Redis cluster
resource "aws_elasticache_cluster" "redis_cluster" {
  cluster_id           = "redis-cluster-example"
  engine               = "redis"
  node_type            = "cache.t2.micro"
  num_cache_nodes      = 1
  parameter_group_name = "default.redis6.x"
  port                 = 6379
}