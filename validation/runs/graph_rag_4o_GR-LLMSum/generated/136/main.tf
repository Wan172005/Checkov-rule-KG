provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "example" {
  user_id       = "exampleUserId"
  user_name     = "exampleUserName"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo"
  engine        = "redis"
  passwords     = ["examplePassword123"]
}