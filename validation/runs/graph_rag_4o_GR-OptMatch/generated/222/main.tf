# Provider configuration for us-east-2 (primary region)
provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

# Provider configuration for us-west-2 (replica region)
provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

# Primary DynamoDB table in us-east-2
resource "aws_dynamodb_table" "primary_table" {
  provider         = aws.us-east-2
  name             = "example-global-table"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  # Replica configuration for us-west-2
  replica {
    region_name = "us-west-2"
  }

  tags = {
    Environment = "Production"
    Application = "GlobalTableExample"
  }
}