provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_parameter_group" "custom" {
  name        = "custom-dax-parameter-group"
  description = "Custom DAX parameter group for optimized settings"

  parameters {
    name  = "query-ttl-millis"
    value = "200000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "300000"
  }
}