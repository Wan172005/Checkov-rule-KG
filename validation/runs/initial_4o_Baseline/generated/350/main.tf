provider "aws" {
  region = "us-east-1"
}

resource "aws_db_option_group" "option_group_pike" {
  name                = "option-group-pike"
  engine_name         = "sqlserver-ee"
  major_engine_version = "11"
  
  option {
    option_name = "SQLSERVER_BACKUP_RESTORE"
    port       = 1433
  }

  option {
    option_name = "SQLSERVER_HA"
    port       = 1433
  }
}