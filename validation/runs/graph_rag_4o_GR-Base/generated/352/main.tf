provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "sqlserver_audit_role" {
  name               = "sqlserver-audit-role"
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
}

resource "aws_iam_policy" "sqlserver_audit_policy" {
  name        = "sqlserver-audit-policy"
  description = "Policy for SQL Server audit logs"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Effect": "Allow",
      "Resource": [
        "${aws_s3_bucket.audit_logs.arn}",
        "${aws_s3_bucket.audit_logs.arn}/*"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "sqlserver_audit_role_attachment" {
  role       = aws_iam_role.sqlserver_audit_role.name
  policy_arn = aws_iam_policy.sqlserver_audit_policy.arn
}

resource "aws_s3_bucket" "audit_logs" {
  bucket = "sqlserver-audit-logs-bucket"
  acl    = "private"
}

resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  option_group_description = "Option group for SQL Server with audit and TDE"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11.00"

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
}