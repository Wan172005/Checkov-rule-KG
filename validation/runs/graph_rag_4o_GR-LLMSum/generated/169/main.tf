terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 4.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_parameter_group" "custom" {
  name        = "custom-dax-parameter-group"
  description = "Custom DAX parameter group for optimized query and record TTL settings"

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "200000"
  }
}