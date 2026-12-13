provider "aws" {
  alias  = "us_west_1"
  region = "us-west-1"
}

provider "aws" {
  alias  = "us_west_2"
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  provider         = aws.us_west_1
  name             = "example-table"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  replica {
    region_name = "us-west-2"
  }

  tags = {
    Environment = "Production"
    Owner       = "TeamA"
  }
}