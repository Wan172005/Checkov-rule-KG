provider "aws" {
  region = "us-east-1"
}

# Create a Kinesis Stream for input
resource "aws_kinesis_stream" "input_stream" {
  name        = "example-input-stream"
  shard_count = 1
}

# Create a Kinesis Firehose Delivery Stream for output
resource "aws_kinesis_firehose_delivery_stream" "output_stream" {
  name        = "example-output-stream"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.example.arn
    buffer_size        = 5
    buffer_interval    = 300
    compression_format = "UNCOMPRESSED"
  }
}

# Create an S3 bucket for Firehose output
resource "aws_s3_bucket" "example" {
  bucket = "example-firehose-output-bucket"
}

# Create an IAM Role for the Kinesis Analytics Application
resource "aws_iam_role" "analytics_role" {
  name = "example-kinesis-analytics-role"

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

# Attach a policy to the IAM Role
resource "aws_iam_role_policy" "analytics_policy" {
  role = aws_iam_role.analytics_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "kinesis:ListShards",
          "firehose:PutRecord",
          "firehose:PutRecordBatch",
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

# Create an IAM Role for the Firehose Delivery Stream
resource "aws_iam_role" "firehose_role" {
  name = "example-firehose-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the Firehose IAM Role
resource "aws_iam_role_policy" "firehose_policy" {
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.example.arn,
          "${aws_s3_bucket.example.arn}/*"
        ]
      }
    ]
  })
}

# Create a CloudWatch Log Group for the application
resource "aws_cloudwatch_log_group" "log_group" {
  name = "example-kinesis-analytics-log-group"
}

# Create a CloudWatch Log Stream for the application
resource "aws_cloudwatch_log_stream" "log_stream" {
  name           = "example-kinesis-analytics-log-stream"
  log_group_name = aws_cloudwatch_log_group.log_group.name
}

# Create the Kinesis Analytics V2 Application
resource "aws_kinesisanalyticsv2_application" "analytics_app" {
  name                   = "example-sql-application"
  runtime_environment    = "SQL-1_0"
  service_execution_role = aws_iam_role.analytics_role.arn

  application_configuration {
    application_code_configuration {
      code_content {
        text_content = <<-EOT
          CREATE OR REPLACE STREAM "DESTINATION_SQL_STREAM" (
            "column1" VARCHAR(8),
            "column2" DOUBLE
          );

          CREATE OR REPLACE PUMP "STREAM_PUMP" AS
          INSERT INTO "DESTINATION_SQL_STREAM"
          SELECT STREAM "column1", "column2"
          FROM "SOURCE_SQL_STREAM_001";
        EOT
      }

      code_content_type = "PLAINTEXT"
    }

    sql_application_configuration {
      input {
        name_prefix = "SOURCE_SQL_STREAM"

        input_parallelism {
          count = 1
        }

        input_schema {
          record_column {
            name     = "column1"
            sql_type = "VARCHAR(8)"
            mapping  = "$.column1"
          }

          record_column {
            name     = "column2"
            sql_type = "DOUBLE"
            mapping  = "$.column2"
          }

          record_format {
            record_format_type = "JSON"

            mapping_parameters {
              json_mapping_parameters {
                record_row_path = "$"
              }
            }
          }
        }

        kinesis_streams_input {
          resource_arn = aws_kinesis_stream.input_stream.arn
        }
      }

      output {
        name = "DESTINATION_SQL_STREAM"

        destination_schema {
          record_format_type = "JSON"
        }

        kinesis_firehose_output {
          resource_arn = aws_kinesis_firehose_delivery_stream.output_stream.arn
        }
      }
    }
  }

  cloudwatch_logging_options {
    log_stream_arn = aws_cloudwatch_log_stream.log_stream.arn
  }
}