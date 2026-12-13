provider "aws" {
  region = "us-east-1"
}

resource "aws_db_option_group" "option_group_pike" {
  name                = "option-group-pike"
  engine_name         = "sqlserver-ee"
  major_engine_version = "11"
  option_group_description = "Option group for SQL Server EE with audit and TDE options"

  option {
    option_name = "SQLSERVER_AUDIT"
    option_settings {
      name  = "IAM_ROLE_ARN"
      value = var.iam_role_arn
    }
    option_settings {
      name  = "S3_BUCKET_ARN"
      value = var.s3_bucket_arn
    }
  }

  option {
    option_name = "TDE"
  }
}

variable "iam_role_arn" {
  description = "The ARN of the IAM role for SQL Server audit."
  default     = "arn:aws:iam::123456789012:role/example-role"
}

variable "s3_bucket_arn" {
  description = "The ARN of the S3 bucket for SQL Server audit."
  default     = "arn:aws:s3:::example-bucket"
}