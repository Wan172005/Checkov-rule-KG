provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for SQL Server audit logs
resource "aws_s3_bucket" "audit_logs" {
  bucket = "sqlserver-audit-logs-example"
  acl    = "private"

  tags = {
    Name        = "SQLServerAuditLogs"
    Environment = "Production"
  }
}

# Create an IAM role for SQL Server audit logging
resource "aws_iam_role" "sqlserver_audit_role" {
  name = "sqlserver-audit-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "rds.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role to allow access to the S3 bucket
resource "aws_iam_policy" "sqlserver_audit_policy" {
  name        = "sqlserver-audit-policy"
  description = "Policy to allow RDS to write audit logs to S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.audit_logs.arn,
          "${aws_s3_bucket.audit_logs.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "sqlserver_audit_role_attachment" {
  role       = aws_iam_role.sqlserver_audit_role.name
  policy_arn = aws_iam_policy.sqlserver_audit_policy.arn
}

# Create the RDS option group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"
  option_group_description = "Option group for SQL Server with SQLSERVER_AUDIT and TDE options"

  option {
    option_name = "SQLSERVER_AUDIT"

    option_settings {
      name  = "IAM_ROLE_ARN"
      value = aws_iam_role.sqlserver_audit_role.arn
    }

    option_settings {
      name  = "S3_BUCKET_ARN"
      value = aws_s3_bucket.audit_logs.arn
    }
  }

  option {
    option_name = "TDE"
  }

  tags = {
    Name        = "OptionGroupPike"
    Environment = "Production"
  }
}