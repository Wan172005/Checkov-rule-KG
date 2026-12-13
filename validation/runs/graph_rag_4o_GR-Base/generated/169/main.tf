provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_parameter_group" "custom" {
  name = "custom-dax-parameter-group"

  parameters {
    name  = "query-ttl-millis"
    value = "200000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "300000"
  }

  parameters {
    name  = "read-ahead-ttl-millis"
    value = "150000"
  }
}