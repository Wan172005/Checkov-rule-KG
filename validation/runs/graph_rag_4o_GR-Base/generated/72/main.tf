provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store the SQL application code
resource "aws_s3_bucket" "sql_app_bucket" {
  bucket = "kinesis-sql-application-bucket"
}

# S3 Object to store the SQL application code
resource "aws_s3_object" "sql_app_code" {
  bucket = aws_s3_bucket.sql_app_bucket.id
  key    = "sql-application-code.sql"
  source = "path/to/your/sql-application-code.sql" # Replace with the actual path to your SQL code
}

# IAM Role for the Kinesis Analytics V2 Application
resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-v2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for the Kinesis Analytics V2 Application Role
resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-v2-policy"
  description = "Policy for Kinesis Analytics V2 Application to access S3 and other resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.sql_app_bucket.arn,
          "${aws_s3_bucket.sql_app_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

# Kinesis Analytics V2 Application
resource "aws_kinesisanalyticsv2_application" "sql_application" {
  name                   = "kinesis-sql-application"
  runtime_environment    = "SQL-1_0"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn

  application_configuration {
    application_code_configuration {
      code_content {
        s3_content_location {
          bucket_arn = aws_s3_bucket.sql_app_bucket.arn
          file_key   = aws_s3_object.sql_app_code.key
        }
      }

      code_content_type = "PLAINTEXT"
    }
  }

  tags = {
    Environment = "development"
    Application = "kinesis-sql"
  }
}