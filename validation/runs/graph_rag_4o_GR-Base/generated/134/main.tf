provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUserId" # Unique identifier for the user
  user_name     = "redisUser"  # Username for the ElastiCache user
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo" # Access permissions string
  engine        = "redis"      # Specify the engine as Redis
  passwords     = ["securePassword123!"] # Password for the user
}