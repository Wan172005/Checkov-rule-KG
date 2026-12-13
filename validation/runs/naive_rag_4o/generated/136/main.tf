provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "example_user" {
  user_id       = "exampleUserId"
  user_name     = "exampleUserName"
  access_string = "on ~* +@all"
  engine        = "redis"

  authentication_mode {
    type      = "password"
    passwords = ["securePassword123", "backupPassword456"]
  }

  tags = {
    Environment = "Production"
    Project     = "ElastiCacheSetup"
  }
}