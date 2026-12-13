provider "aws" {
  region = "us-east-1"
}

provider "awsalternate" {
  region = "us-west-1"
}

provider "awsthird" {
  region = "us-west-2"
}

data "aws_region" "current" {}

data "aws_region" "alternate" {
  provider = "awsalternate"
}

data "aws_region" "third" {
  provider = "awsthird"
}

resource "aws_dynamodb_table" "global_game_scores" {
  name             = "GlobalGameScores"
  billing_mode     = "PAY_PER_REQUEST"
  hash_key         = "UserId"
  range_key        = "GameTitle"
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  attribute {
    name = "UserId"
    type = "S"
  }

  attribute {
    name = "GameTitle"
    type = "S"
  }

  attribute {
    name = "TopScore"
    type = "N"
  }

  ttl {
    attribute_name = "TimeToExist"
    enabled        = true
  }

  global_secondary_index {
    name               = "GameTitleIndex"
    hash_key           = "GameTitle"
    range_key          = "TopScore"
    projection_type    = "INCLUDE"
    non_key_attributes = ["UserId"]
  }

  replica {
    region_name = data.aws_region.alternate.name
  }

  replica {
    region_name = data.aws_region.third.name
    propagate_tags = true
  }

  tags = {
    Name        = "GlobalGameScores"
    Environment = "production"
  }
}

resource "aws_dynamodb_tag" "replica_tag_us_west_1" {
  resource_arn = replace(aws_dynamodb_table.global_game_scores.arn, data.aws_region.current.name, data.aws_region.alternate.name)
  key          = "Region"
  value        = "us-west-1"
}

resource "aws_dynamodb_tag" "replica_tag_us_west_2" {
  resource_arn = replace(aws_dynamodb_table.global_game_scores.arn, data.aws_region.current.name, data.aws_region.third.name)
  key          = "Region"
  value        = "us-west-2"
}