provider "aws" {
  alias  = "primary"
  region = "us-west-2"
}

provider "aws" {
  alias  = "secondary"
  region = "us-east-2"
}

resource "aws_dynamodb_table" "global_table" {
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

  tags = {
    Environment = "Production"
    Owner       = "TerraformAI"
  }
}

resource "aws_dynamodb_table_replica" "replica" {
  provider         = aws.secondary
  global_table_arn = aws_dynamodb_table.global_table.arn

  tags = {
    Environment = "Production"
    Owner       = "TerraformAI"
  }
}