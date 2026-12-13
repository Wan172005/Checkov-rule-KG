terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_dax_parameter_group" "custom_dax_pg" {
  name        = "custom-dax-parameter-group"
  description = "Custom DAX parameter group for optimized performance"

  parameters {
    name  = "query-ttl-millis"
    value = "200000" # Set query TTL to 200 seconds
  }

  parameters {
    name  = "record-ttl-millis"
    value = "300000" # Set record TTL to 300 seconds
  }

  parameters {
    name  = "read-consistency"
    value = "eventual" # Set read consistency to eventual
  }
}