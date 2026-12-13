provider "aws" {
  region = "us-east-1"
}

# Create an IAM Role for SQLSERVER_AUDIT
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

# Attach a policy to the IAM Role for S3 access
resource "aws_iam_policy" "sqlserver_audit_policy" {
  name        = "sqlserver-audit-policy"
  description = "Policy to allow RDS SQL Server audit access to S3 bucket"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:PutObject",
        "s3:GetObject",
        "s3:ListBucket"
      ],
      "Resource": [
        "${aws_s3_bucket.audit_bucket.arn}",
        "${aws_s3_bucket.audit_bucket.arn}/*"
      ]
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "sqlserver_audit_policy_attachment" {
  role       = aws_iam_role.sqlserver_audit_role.name
  policy_arn = aws_iam_policy.sqlserver_audit_policy.arn
}

# Create an S3 bucket for SQLSERVER_AUDIT
resource "aws_s3_bucket" "audit_bucket" {
  bucket = "sqlserver-audit-bucket"
  acl    = "private"
}

# Create the RDS Option Group
resource "aws_db_option_group" "option_group_pike" {
  name                     = "option-group-pike"
  option_group_description = "Option group for Pike with SQLSERVER_AUDIT and TDE"
  engine_name              = "sqlserver-ee"
  major_engine_version     = "11"

  option {
    option_name = "SQLSERVER_AUDIT"

    option_settings {
      name  = "IAM_ROLE_ARN"
      value = aws_iam_role.sqlserver_audit_role.arn
    }

    option_settings {
      name  = "S3_BUCKET_ARN"
      value = aws_s3_bucket.audit_bucket.arn
    }
  }

  option {
    option_name = "TDE"
  }
}