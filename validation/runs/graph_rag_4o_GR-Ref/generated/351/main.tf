provider "aws" {
  region = "us-west-2" # Specify a valid AWS region
}

resource "aws_rds_option_group" "option_group_pike" {
  name               = "option-group-pike"
  engine_name        = "sqlserver-ee"
  major_engine_version = "11"
  option_group_description = "Option group for SQL Server Enterprise Edition with audit and TDE options"

  option {
    option_name = "SQLSERVER_AUDIT"
  }

  option {
    option_name = "TDE"
  }

  tags = {
    Name        = "option-group-pike"
    Environment = "production"
  }
}