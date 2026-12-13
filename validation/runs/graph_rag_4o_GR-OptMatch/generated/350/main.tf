# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# Define the AWS RDS Option Group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"
  option_group_description = "Option group for SQL Server Enterprise Edition with major version 11"
}