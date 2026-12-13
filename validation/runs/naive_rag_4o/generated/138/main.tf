terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  required_version = ">= 1.5.0"
}

provider "aws" {
  region = "us-east-1" # Specify your desired AWS region
}

resource "aws_elasticache_user_group_association" "example" {
  user_group_id = "existingUserGroupId" # Replace with the ID of the existing user group
  user_id       = "existingUserId"     # Replace with the ID of the existing user
}