provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUserID"
  user_name     = "redisUser"
  access_string = "on ~* +@all"
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["securePassword1", "securePassword2"]
  }

  tags = {
    Environment = "Production"
    Application = "RedisAuth"
  }
}