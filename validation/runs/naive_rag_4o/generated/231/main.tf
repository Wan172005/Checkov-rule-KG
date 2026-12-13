terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_dynamodb_table" "example" {
  name           = "example-dynamodb-table"
  billing_mode   = "PAY_PER_REQUEST" # On-demand mode
  hash_key       = "id"              # Primary key

  attribute {
    name = "id"
    type = "S" # String type
  }

  server_side_encryption {
    enabled = true
  }

  tags = {
    Environment = "Production"
    Project     = "TerraformAI"
  }
}