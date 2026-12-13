provider "aws" {
  alias  = "us-west-1"
  region = "us-west-1"
}

provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

resource "aws_dynamodb_table" "main_table" {
  provider         = aws.us-west-1
  name             = "MyGlobalTable"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  lifecycle {
    ignore_changes = [replica]
  }

  tags = {
    Environment = "production"
    Name        = "MyGlobalTable"
  }
}

resource "aws_dynamodb_table_replica" "replica_table" {
  provider         = aws.us-west-2
  global_table_arn = aws_dynamodb_table.main_table.arn

  tags = {
    Environment = "production"
    Name        = "MyGlobalTableReplica"
  }
}