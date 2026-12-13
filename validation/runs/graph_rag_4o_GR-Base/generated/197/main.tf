provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "user1" {
  user_id       = "user1ID"
  user_name     = "user1"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["passwordUser1"]
}

resource "aws_elasticache_user" "user2" {
  user_id       = "user2ID"
  user_name     = "user2"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["passwordUser2"]
}

resource "aws_elasticache_user" "user3" {
  user_id       = "user3ID"
  user_name     = "user3"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["passwordUser3"]
}

resource "aws_elasticache_user_group" "user_group" {
  engine        = "redis"
  user_group_id = "userGroupID"
  user_ids      = [
    aws_elasticache_user.user1.user_id,
    aws_elasticache_user.user2.user_id,
    aws_elasticache_user.user3.user_id
  ]

  lifecycle {
    ignore_changes = [user_ids]
  }
}

resource "aws_elasticache_user_group_association" "user1_association" {
  user_group_id = aws_elasticache_user_group.user_group.user_group_id
  user_id       = aws_elasticache_user.user1.user_id
}

resource "aws_elasticache_user_group_association" "user2_association" {
  user_group_id = aws_elasticache_user_group.user_group.user_group_id
  user_id       = aws_elasticache_user.user2.user_id
}

resource "aws_elasticache_user_group_association" "user3_association" {
  user_group_id = aws_elasticache_user_group.user_group.user_group_id
  user_id       = aws_elasticache_user.user3.user_id
}