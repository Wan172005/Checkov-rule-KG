# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify a valid AWS region
}

# AWS RDS Option Group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  option_group_description = "Option group for SQL Server Enterprise Edition"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"

  # Example option block for SQL Server
  option {
    option_name = "Timezone"

    option_settings {
      name  = "TIME_ZONE"
      value = "UTC"
    }
  }

  option {
    option_name = "SQLSERVER_BACKUP_RESTORE"

    option_settings {
      name  = "IAM_ROLE_ARN"
      value = aws_iam_role.example.arn
    }
  }

  tags = {
    Environment = "Production"
    Owner       = "TerraformUser"
  }
}

# IAM Role for SQL Server Backup Restore (Required for the option block above)
resource "aws_iam_role" "example" {
  name               = "sqlserver-backup-restore-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "rds.amazonaws.com"
      }
    }
  ]
}
EOF

  tags = {
    Environment = "Production"
    Owner       = "TerraformUser"
  }
}