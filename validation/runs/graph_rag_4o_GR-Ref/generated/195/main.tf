# AWS Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Create an ElastiCache User with IAM Authentication
resource "aws_elasticache_user" "example" {
  user_id       = "exampleUserId"          # Unique ID for the ElastiCache user
  user_name     = "exampleUserName"        # Username for the ElastiCache user
  access_string = "on ~* +@all"            # Access permissions string
  engine        = "redis"                  # Specify the engine (Redis in this case)

  # Enable IAM Authentication
  authentication_mode {
    type = "iam"                           # Use IAM authentication
  }

  # Optional Tags for Resource Management
  tags = {
    Environment = "Production"
    Project     = "ElastiCacheIAMAuth"
  }
}