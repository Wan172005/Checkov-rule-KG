# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# Custom DAX Parameter Group
resource "aws_dax_parameter_group" "custom" {
  name        = "custom-dax-parameter-group"
  description = "Custom parameter group for DAX cluster optimization"

  parameters {
    name  = "query-ttl-millis"
    value = "200000"
  }

  parameters {
    name  = "record-ttl-millis"
    value = "300000"
  }

  parameters {
    name  = "read-consistency"
    value = "eventual"
  }
}