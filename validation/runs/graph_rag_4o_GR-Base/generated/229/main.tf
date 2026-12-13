provider "aws" {
  alias  = "main"
  region = "us-west-2"
}

provider "aws" {
  alias  = "replica"
  region = "us-east-1"
}

resource "aws_dynamodb_table" "main_table" {
  provider         = aws.main
  name             = "PointInTimeRecoveryTable"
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
    Name        = "MainDynamoDBTable"
  }
}

resource "aws_dynamodb_table_replica" "replica_table" {
  provider         = aws.replica
  global_table_arn = aws_dynamodb_table.main_table.arn
  point_in_time_recovery = true

  tags = {
    Environment = "production"
    Name        = "ReplicaDynamoDBTable"
  }
}