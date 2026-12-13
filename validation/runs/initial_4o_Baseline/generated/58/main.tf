provider "aws" {
  region = "us-west-2"
}

resource "aws_kinesis_stream" "example_stream" {
  name        = "example-stream"
  shard_count = 1
}

resource "aws_kinesisanalyticsv2_application" "example_application" {
  name = "example-analytics-application"
  runtime_environment = "FLINK-1_13"
  service_execution_role_arn = aws_iam_role.kinesis_analytics_role.arn

  application_configuration {
    sql_configuration {
      sql = "SELECT * FROM example_stream"
      schema {
        record_format_type = "JSON"
        record_columns {
          name = "data"
          sql_type = "VARCHAR(64)"
          mapping = "$.data"
        }
      }
    }
  }

  application_code_configuration {
    code_content {
      text_content = "your_flink_job_code_here"
    }
    code_content_type = "SOURCE_CODE"
  }
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis_analytics_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kinesis-analytics.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "analytics_policy_attachment" {
  name       = "attachKinesisAnalyticsRecordsPolicy"
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
  roles      = [aws_iam_role.kinesis_analytics_role.name]
}