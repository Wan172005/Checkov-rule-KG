provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

resource "aws_dynamodb_table" "main_table" {
  provider         = aws.us-east-2
  name             = "TestTable"
  hash_key         = "UserId"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "UserId"
    type = "S"
  }

  lifecycle {
    ignore_changes = [replica]
  }

  tags = {
    Environment = "production"
    Name        = "MainTable"
  }
}

resource "aws_dynamodb_table_replica" "replica_table" {
  provider         = aws.us-west-2
  global_table_arn = aws_dynamodb_table.main_table.arn

  tags = {
    Environment = "production"
    Name        = "ReplicaTable"
  }
}