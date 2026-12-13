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

resource "aws_elasticache_user" "user1" {
  user_id       = "user1Id"
  user_name     = "user1"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["password1"]
}

resource "aws_elasticache_user" "user2" {
  user_id       = "user2Id"
  user_name     = "user2"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["password2"]
}

resource "aws_elasticache_user" "user3" {
  user_id       = "user3Id"
  user_name     = "user3"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["password3"]
}

resource "aws_elasticache_user_group" "user_group" {
  engine        = "redis"
  user_group_id = "userGroupId"
  user_ids      = [
    aws_elasticache_user.user1.user_id,
    aws_elasticache_user.user2.user_id,
    aws_elasticache_user.user3.user_id
  ]
}