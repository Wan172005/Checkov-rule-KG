provider "aws" {
  region = "us-east-1"
}

resource "aws_elasticache_user" "example" {
  user_id       = "exampleUserId"
  user_name     = "exampleUserName"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["securePassword123"]
  
  tags = {
    Environment = "Production"
    Application = "ExampleApp"
  }
}