provider "aws" {
  region = "us-east-1"
}

# IAM Role for SQLSERVER_AUDIT
data "aws_iam_policy_document" "audit_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["rds.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "audit_role" {
  name               = "sqlserver-audit-role"
  assume_role_policy = data.aws_iam_policy_document.audit_assume_role_policy.json
}

# RDS Option Group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  option_group_description = "Option group for Pike with SQLSERVER_AUDIT and TDE"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"

  option {
    option_name = "SQLSERVER_AUDIT"

    option_settings {
      name  = "IAM_ROLE_ARN"
      value = aws_iam_role.audit_role.arn
    }

    option_settings {
      name  = "S3_BUCKET_ARN"
      value = "arn:aws:s3:::example-audit-bucket" # Replace with your actual S3 bucket ARN
    }
  }

  option {
    option_name = "TDE"
  }
}