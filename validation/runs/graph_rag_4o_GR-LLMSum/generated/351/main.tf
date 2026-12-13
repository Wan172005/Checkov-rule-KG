# Provider Configuration
provider "aws" {
  region = "us-west-2" # Specify the desired AWS region
}

# RDS Option Group
resource "aws_db_option_group" "option_group_pike" {
  name                 = "option-group-pike"
  engine_name          = "sqlserver-ee"
  major_engine_version = "11"
  option_group_description = "Option group for SQL Server Enterprise Edition with SQLSERVER_AUDIT and TDE options"

  # SQLSERVER_AUDIT Option
  option {
    option_name = "SQLSERVER_AUDIT"
  }

  # TDE (Transparent Data Encryption) Option
  option {
    option_name = "TDE"
  }

  # Tags for the option group
  tags = {
    Environment = "Production"
    Project     = "DatabaseSecurity"
  }
}