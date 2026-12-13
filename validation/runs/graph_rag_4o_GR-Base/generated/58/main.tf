provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "flink_code_bucket" {
  bucket = "flink-application-code-bucket"
}

resource "aws_s3_object" "flink_code" {
  bucket = aws_s3_bucket.flink_code_bucket.id
  key    = "flink-app.jar"
  source = "path/to/your/flink-app.jar" # Replace with the actual path to your Flink application JAR file
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-policy"
  description = "Policy for Kinesis Analytics Application to access S3 and other resources"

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
          aws_s3_bucket.flink_code_bucket.arn,
          "${aws_s3_bucket.flink_code_bucket.arn}/*"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

resource "aws_kinesisanalyticsv2_application" "flink_application" {
  name                   = "flink-application"
  runtime_environment    = "FLINK-1_8"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn

  application_configuration {
    application_code_configuration {
      code_content {
        s3_content_location {
          bucket_arn = aws_s3_bucket.flink_code_bucket.arn
          file_key   = aws_s3_object.flink_code.key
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
        auto_scaling_enabled = true
        configuration_type   = "DEFAULT"
      }
    }
  }

  tags = {
    Environment = "development"
  }
}