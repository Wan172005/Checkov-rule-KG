provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "example" {
  user_id       = "exampleUserId"
  user_name     = "exampleUserName"
  access_string = "on ~* +@all"
  engine        = "redis"

  authentication_mode {
    type = "iam"
  }

  tags = {
    Environment = "Production"
    Project     = "ElastiCacheIAMAuth"
  }
}