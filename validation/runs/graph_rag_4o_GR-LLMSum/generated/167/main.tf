# Provider configuration for primary and replica regions
provider "aws" {
  alias  = "primary"
  region = "us-west-2"
}

provider "aws" {
  alias  = "replica"
  region = "us-east-2"
}

# DynamoDB Table in the primary region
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

  tags = {
    Environment = "Production"
    Project     = "GlobalTableDemo"
  }
}

# DynamoDB Table Replica in the secondary region
resource "aws_dynamodb_table_replica" "replica_table" {
  provider         = aws.replica
  global_table_arn = aws_dynamodb_table.primary_table.arn

  tags = {
    Environment = "Production"
    Project     = "GlobalTableDemo"
  }
}