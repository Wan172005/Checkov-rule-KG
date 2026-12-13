provider "aws" {
  region = "us-east-1"
}

# Create an IAM user
resource "aws_iam_user" "elasticache_user" {
  name = "elasticache-iam-user"
  path = "/"
  tags = {
    Environment = "Production"
    Role        = "ElastiCacheUser"
  }
}

# Create an ElastiCache user with IAM authentication
resource "aws_elasticache_user" "elasticache_user" {
  user_id       = "elasticache-user-id"
  user_name     = "elasticache-user-name"
  access_string = "on ~* +@all" # Full access permissions
  engine        = "redis"

  authentication_mode {
    type = "iam"
  }

  tags = {
    Environment = "Production"
    Role        = "ElastiCacheUser"
  }
}