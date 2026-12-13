provider "aws" {
  region = "us-east-1"
}

resource "aws_dax_parameter_group" "example" {
  name        = "example-dax-parameter-group"
  description = "A custom DAX parameter group for demonstration purposes."

  parameters {
    name  = "query-ttl-millis"
    value = "100000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "200000"
  }
}