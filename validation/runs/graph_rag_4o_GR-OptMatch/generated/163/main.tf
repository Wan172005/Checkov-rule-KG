# Providers for each region
provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us-west-1"
  region = "us-west-1"
}

provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

# DynamoDB Table in us-east-1
resource "aws_dynamodb_table" "us-east-1" {
  provider = aws.us-east-1

  name             = "GlobalTableExample"
  hash_key         = "Id"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  read_capacity    = 5
  write_capacity   = 5

  attribute {
    name = "Id"
    type = "S"
  }
}

# DynamoDB Table in us-west-1
resource "aws_dynamodb_table" "us-west-1" {
  provider = aws.us-west-1

  name             = "GlobalTableExample"
  hash_key         = "Id"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  read_capacity    = 5
  write_capacity   = 5

  attribute {
    name = "Id"
    type = "S"
  }
}

# DynamoDB Table in us-west-2
resource "aws_dynamodb_table" "us-west-2" {
  provider = aws.us-west-2

  name             = "GlobalTableExample"
  hash_key         = "Id"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"
  read_capacity    = 5
  write_capacity   = 5

  attribute {
    name = "Id"
    type = "S"
  }
}

# Global Table linking the regional tables
resource "aws_dynamodb_global_table" "global_table" {
  depends_on = [
    aws_dynamodb_table.us-east-1,
    aws_dynamodb_table.us-west-1,
    aws_dynamodb_table.us-west-2,
  ]
  provider = aws.us-east-1

  name = "GlobalTableExample"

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