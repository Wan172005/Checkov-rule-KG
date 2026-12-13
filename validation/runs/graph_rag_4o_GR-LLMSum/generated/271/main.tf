provider "aws" {
  region = "us-east-1"
}

# Primary S3 bucket
resource "aws_s3_bucket" "primary" {
  bucket = "mybucket"
}

# Secondary S3 bucket for analytics data export
resource "aws_s3_bucket" "analytics_destination" {
  bucket = "analytics-destination-bucket"
}

# IAM policy for analytics data export
resource "aws_iam_policy" "analytics_export_policy" {
  name        = "analytics-export-policy"
  description = "Policy to allow analytics data export to the destination bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.analytics_destination.arn}/*"
      }
    ]
  })
}

# IAM role for analytics data export
resource "aws_iam_role" "analytics_export_role" {
  name               = "analytics-export-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = {
          Service = "s3.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "analytics_export_attachment" {
  role       = aws_iam_role.analytics_export_role.name
  policy_arn = aws_iam_policy.analytics_export_policy.arn
}

# S3 bucket analytics configuration
resource "aws_s3_bucket_analytics_configuration" "analytics_config" {
  bucket = aws_s3_bucket.primary.id
  name   = "EntireBucketAnalytics"

  storage_class_analysis {
    data_export {
      output_schema_version = "V_1"

      destination {
        s3_bucket_destination {
          bucket_arn = aws_s3_bucket.analytics_destination.arn
          format     = "CSV"

          # Use the IAM role for data export
          role_arn = aws_iam_role.analytics_export_role.arn
        }
      }
    }
  }
}