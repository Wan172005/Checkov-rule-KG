provider "aws" {
  region = "us-west-2"
}

resource "aws_dax_parameter_group" "my_dax_parameter_group" {
  name        = "myDaxParameterGroup"
  description = "My DAX Parameter Group"

  parameter {
    name  = "IN_MEMORY_CACHE_SIZE"
    value = "1024"
  }

  parameter {
    name  = "MAX_DATASET_SIZE"
    value = "1048576"
  }
}