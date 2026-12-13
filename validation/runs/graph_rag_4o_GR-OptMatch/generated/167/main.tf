provider "aws" {
  alias  = "primary"
  region = "us-west-2"
}

provider "aws" {
  alias  = "replica"
  region = "us-east-2"
}

resource "aws_dynamodb_table" "primary_table" {
  provider         = aws.primary
  name             = "GlobalTableExample"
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
}

resource "aws_dynamodb_table_replica" "replica_table" {
  provider         = aws.replica
  global_table_arn = aws_dynamodb_table.primary_table.arn

  deletion_protection_enabled = true
  point_in_time_recovery      = true

  tags = {
    Environment = "Production"
    Owner       = "TerraformAI"
  }
}