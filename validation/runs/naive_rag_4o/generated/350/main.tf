terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"
  option_group_description = "Option group for SQL Server Enterprise Edition with major engine version 11"

  option {
    option_name = "SQLSERVER_BACKUP_RESTORE" # Example option
    option_settings {
      name  = "IAM_ROLE_ARN"
      value = "arn:aws:iam::123456789012:role/SQLServerBackupRestoreRole" # Replace with a valid IAM role ARN
    }
  }

  option {
    option_name = "SQLSERVER_AUDIT" # Example option
    option_settings {
      name  = "AUDIT_LOG_DESTINATION"
      value = "s3://my-audit-logs-bucket" # Replace with a valid S3 bucket
    }
  }
}