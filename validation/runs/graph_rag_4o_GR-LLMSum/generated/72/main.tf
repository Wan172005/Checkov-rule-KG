provider "aws" {
  region = "us-east-1"
}

# Create a CloudWatch Log Group and Log Stream for the application
resource "aws_cloudwatch_log_group" "kinesis_log_group" {
  name = "kinesis-v2-sql-application-log-group"
}

resource "aws_cloudwatch_log_stream" "kinesis_log_stream" {
  name           = "kinesis-v2-sql-application-log-stream"
  log_group_name = aws_cloudwatch_log_group.kinesis_log_group.name
}

# Create an IAM Role for the Kinesis Analytics Application
resource "aws_iam_role" "kinesis_analytics_role" {
  name = "kinesis-analytics-v2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM Role
resource "aws_iam_policy" "kinesis_analytics_policy" {
  name = "kinesis-analytics-v2-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "kinesis:DescribeStream",
          "kinesis:GetShardIterator",
          "kinesis:GetRecords",
          "firehose:PutRecord",
          "firehose:PutRecordBatch",
          "logs:PutLogEvents"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

# Create a Kinesis Stream for input
resource "aws_kinesis_stream" "input_stream" {
  name        = "kinesis-input-stream"
  shard_count = 1
}

# Create a Kinesis Firehose Delivery Stream for output
resource "aws_kinesis_firehose_delivery_stream" "output_stream" {
  name        = "kinesis-output-stream"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.kinesis_analytics_role.arn
    bucket_arn         = aws_s3_bucket.kinesis_output_bucket.arn
    buffer_size        = 5
    buffer_interval    = 300
    compression_format = "UNCOMPRESSED"
  }
}

# Create an S3 bucket for Firehose output
resource "aws_s3_bucket" "kinesis_output_bucket" {
  bucket = "kinesis-output-bucket-example"
}

# Create the Kinesis Analytics V2 Application
resource "aws_kinesisanalyticsv2_application" "sql_application" {
  name                   = "kinesis-v2-sql-application"
  runtime_environment    = "SQL-1_0"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn

  application_configuration {
    application_code_configuration {
      code_content {
        text_content = <<EOT
          SELECT STREAM * FROM input_stream;
        EOT
      }

      code_content_type = "PLAINTEXT"
    }

    sql_application_configuration {
      input {
        name_prefix = "input_stream"

        input_parallelism {
          count = 1
        }

        input_schema {
          record_column {
            name     = "column1"
            sql_type = "VARCHAR(8)"
            mapping  = "$.column1"
          }

          record_encoding = "UTF-8"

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
        name = "output_stream"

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
    log_stream_arn = aws_cloudwatch_log_stream.kinesis_log_stream.arn
  }
}