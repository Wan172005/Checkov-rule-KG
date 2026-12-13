provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store the Flink application JAR
resource "aws_s3_bucket" "flink_app_bucket" {
  bucket = "flink-application-bucket-example"
}

# S3 Object for the Flink application JAR
resource "aws_s3_object" "flink_app_jar" {
  bucket = aws_s3_bucket.flink_app_bucket.id
  key    = "flink-app.jar"
  source = "path/to/your/flink-app.jar" # Replace with the local path to your JAR file
}

# IAM Role for Kinesis Analytics V2 Application
resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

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

# IAM Policy for the IAM Role
resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-policy"
  description = "Policy for Kinesis Analytics V2 Application"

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
          aws_s3_bucket.flink_app_bucket.arn,
          "${aws_s3_bucket.flink_app_bucket.arn}/*"
        ]
      },
      {
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Attach the IAM Policy to the IAM Role
resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

# Kinesis Analytics V2 Application
resource "aws_kinesisanalyticsv2_application" "flink_app" {
  name                   = "flink-application-example"
  runtime_environment    = "FLINK-1_8"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn

  application_configuration {
    application_code_configuration {
      code_content {
        s3_content_location {
          bucket_arn = aws_s3_bucket.flink_app_bucket.arn
          file_key   = aws_s3_object.flink_app_jar.key
        }
      }

      code_content_type = "ZIPFILE"
    }

    flink_application_configuration {
      checkpoint_configuration {
        configuration_type = "DEFAULT"
      }

      monitoring_configuration {
        configuration_type = "DEFAULT"
      }

      parallelism_configuration {
        configuration_type = "DEFAULT"
      }
    }
  }

  tags = {
    Environment = "development"
  }
}