# Provider configuration for us-east-1
provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

# Provider configuration for us-west-1
provider "aws" {
  alias  = "us-west-1"
  region = "us-west-1"
}

# Provider configuration for us-west-2
provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

# DynamoDB Table in us-east-1
resource "aws_dynamodb_table" "us_east_1" {
  provider        = aws.us-east-1
  name            = "GlobalTable"
  hash_key        = "PartitionKey"
  billing_mode    = "PAY_PER_REQUEST"
  stream_enabled  = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Environment = "production"
    Region      = "us-east-1"
  }
}

# DynamoDB Table in us-west-1
resource "aws_dynamodb_table" "us_west_1" {
  provider        = aws.us-west-1
  name            = "GlobalTable"
  hash_key        = "PartitionKey"
  billing_mode    = "PAY_PER_REQUEST"
  stream_enabled  = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Environment = "production"
    Region      = "us-west-1"
  }
}

# DynamoDB Table in us-west-2
resource "aws_dynamodb_table" "us_west_2" {
  provider        = aws.us-west-2
  name            = "GlobalTable"
  hash_key        = "PartitionKey"
  billing_mode    = "PAY_PER_REQUEST"
  stream_enabled  = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PartitionKey"
    type = "S"
  }

  tags = {
    Environment = "production"
    Region      = "us-west-2"
  }
}

# Global Table linking the regional tables
resource "aws_dynamodb_global_table" "global_table" {
  depends_on = [
    aws_dynamodb_table.us_east_1,
    aws_dynamodb_table.us_west_1,
    aws_dynamodb_table.us_west_2,
  ]
  provider = aws.us-east-1

  name = "GlobalTable"

  replica {
    region_name = "us-east-1"
  }

  replica {
    region_name = "us-west-1"
  }

  replica {
    region_name = "us-west-2"
  }
}