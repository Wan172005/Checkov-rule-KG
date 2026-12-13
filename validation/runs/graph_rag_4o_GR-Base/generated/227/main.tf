provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_parameter_group" "example" {
  name = "custom-dax-parameter-group"

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "100000"
  }
}