# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# ElastiCache User Resource
resource "aws_elasticache_user" "redis_user" {
  user_id       = "redis-user-001" # Unique identifier for the user
  user_name     = "redis_user"     # Username for the user
  access_string = "on ~* +@all"    # Access permissions for the user
  engine        = "redis"          # Engine type

  # Authentication mode with password
  authentication_mode {
    type      = "password"
    passwords = ["securepassword123", "backupsecurepassword456"] # Two passwords for redundancy
  }

  # Tags for resource organization
  tags = {
    Environment = "Production"
    Application = "RedisApp"
  }
}