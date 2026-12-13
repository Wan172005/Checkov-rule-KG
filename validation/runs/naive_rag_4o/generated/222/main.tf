provider "aws" {
  alias  = "main"
  region = "us-west-2"
}

provider "aws" {
  alias  = "replica"
  region = "us-east-2"
}

provider "aws" {
  alias  = "replica2"
  region = "us-west-2"
}

resource "aws_dynamodb_table" "example" {
  provider         = aws.main
  name             = "example-table"
  hash_key         = "PrimaryKey"
  billing_mode     = "PAY_PER_REQUEST"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "PrimaryKey"
    type = "S"
  }

  tags = {
    Environment = "Production"
    Owner       = "TerraformAI"
  }

  lifecycle {
    ignore_changes = [replica]
  }
}

resource "aws_dynamodb_table_replica" "replica_us_east_2" {
  provider         = aws.replica
  global_table_arn = aws_dynamodb_table.example.arn

  tags = {
    Region = "us-east-2"
  }
}

resource "aws_dynamodb_table_replica" "replica_us_west_2" {
  provider         = aws.replica2
  global_table_arn = aws_dynamodb_table.example.arn

  tags = {
    Region = "us-west-2"
  }
}