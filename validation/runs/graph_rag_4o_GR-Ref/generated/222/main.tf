# Provider configuration for us-east-2
provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

# Provider configuration for us-west-2
provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

# DynamoDB table in us-east-2
resource "aws_dynamodb_table" "primary" {
  provider         = aws.us-east-2
  name             = "example-table"
  hash_key         = "id"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  # Define the primary key schema
  attribute {
    name = "id"
    type = "S"
  }

  # Replication configuration for us-west-2
  replica {
    region_name = "us-west-2"
  }

  # Lifecycle block to ignore changes to replicas
  lifecycle {
    ignore_changes = [replica]
  }

  tags = {
    Environment = "Production"
    Project     = "DynamoDB-Replication"
  }
}