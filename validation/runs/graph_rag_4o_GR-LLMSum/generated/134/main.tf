terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "redis_user" {
  user_id       = "redisUser123"
  user_name     = "redis_user"
  access_string = "on ~* +@all"
  engine        = "redis"
  passwords     = ["StrongPassword123!", "BackupPassword456!"]

  tags = {
    Environment = "Production"
    Application = "ElastiCache"
  }
}