provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUserId"
  user_name     = "redisUserName"
  access_string = "on ~* +@all" # Grants full access to all keys
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["securePassword123", "backupPassword456"]
  }

  tags = {
    Environment = "Production"
    Application = "RedisApp"
  }
}