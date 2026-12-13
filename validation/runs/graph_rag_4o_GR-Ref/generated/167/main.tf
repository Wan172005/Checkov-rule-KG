provider "aws" {
  alias  = "us-west-2"
  region = "us-west-2"
}

provider "aws" {
  alias  = "us-east-1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "us-east-2"
  region = "us-east-2"
}

resource "aws_dynamodb_table" "global_table" {
  provider         = aws.us-west-2
  name             = "GlobalTableExample"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  replica {
    region_name = "us-east-1"
  }

  replica {
    region_name = "us-east-2"
  }

  lifecycle {
    ignore_changes = [replica]
  }

  tags = {
    Environment = "Production"
    Project     = "GlobalTableDemo"
  }
}