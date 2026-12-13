provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "redis_user" {
  user_id       = "redis-user-001"
  user_name     = "redis_user"
  access_string = "on ~* +@all"
  engine        = "redis"

  passwords = ["securepassword123", "backupsecurepassword456"]

  authentication_mode {
    type = "password"
  }

  tags = {
    Environment = "production"
    Application = "redis-cache"
  }
}