# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# ElastiCache User Resource with IAM Authentication
resource "aws_elasticache_user" "example" {
  user_id       = "exampleUserId"                # Unique identifier for the user
  user_name     = "exampleUserName"              # Username for the ElastiCache user
  access_string = "on ~* +@all"                  # Access permissions string
  engine        = "redis"                        # Caching engine

  # Authentication mode set to IAM
  authentication_mode {
    type = "iam"
  }

  # Optional tags for resource identification
  tags = {
    Environment = "Production"
    Project     = "ElastiCacheSetup"
  }
}