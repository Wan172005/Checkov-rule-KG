provider "aws" {
  region = "us-east-1"
}

# Create an IAM user
resource "aws_iam_user" "elasticache_user" {
  name = "elasticache-iam-user"
  path = "/"
  tags = {
    Environment = "Production"
  }
}

# Associate an SSH public key with the IAM user
resource "aws_iam_user_ssh_key" "elasticache_user_key" {
  username   = aws_iam_user.elasticache_user.name
  encoding   = "SSH"
  public_key = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABAQD3F6tyPEFEzV0LX3X8BsXdMsQz1x2cEikKDEY0aIj41qgxMCP/iteneqXSIFZBp5vizPvaoIR3Um9xK7PGoW8giupGn+EPuxIA4cDM4vzOqOkiMPhz5XK0whEjkVzTo4+S0puvDZuwIsdiW9mxhJc7tgBNL0cYlWSYVkz4G/fslNfRPW5mYAM49f4fhtxPb5ok4Q2Lg9dPKVHO/Bgeu5woMc7RY0p1ej6D4CKFE6lymSDJpW0YHX/wqE9+cfEauh7xZcG0q9t2ta6F6fmX0agvpFyZo8aFbXeUBr7osSCJNgvavWbM/06niWrOvYX2xwWdhXmXSrbX8ZbabVohBK41 mytest@mydomain.com"
}

# Create an ElastiCache user with IAM authentication
resource "aws_elasticache_user" "elasticache_user" {
  user_id       = "elasticache-user-id"
  user_name     = "elasticache-user"
  access_string = "on ~app::* -@all +@read +@hash +@bitmap +@geo -setbit -bitfield -hset -hsetnx -hmset -hincrby -hincrbyfloat -hdel -bitop -geoadd -georadius -georadiusbymember"
  engine        = "redis"
  passwords     = ["password123456789"]
}