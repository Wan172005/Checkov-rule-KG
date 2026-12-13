provider "aws" {
  region = "us-east-1"
}

# IAM Role for Kinesis Analytics Application
data "aws_iam_policy_document" "kinesis_analytics_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["kinesisanalytics.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name               = "kinesis-analytics-role"
  assume_role_policy = data.aws_iam_policy_document.kinesis_analytics_assume_role_policy.json
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "kinesis-analytics-policy"
  description = "Policy for Kinesis Analytics Application to access Kinesis and Firehose"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["kinesis:DescribeStream", "kinesis:GetRecords", "kinesis:GetShardIterator", "kinesis:ListStreams"],
        Effect   = "Allow",
        Resource = "*"
      },
      {
        Action   = ["firehose:PutRecord", "firehose:PutRecordBatch"],
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

# Kinesis Stream for Input
resource "aws_kinesis_stream" "input_stream" {
  name        = "kinesis-input-stream"
  shard_count = 1
}

# Kinesis Firehose Delivery Stream for Output
resource "aws_kinesis_firehose_delivery_stream" "output_stream" {
  name        = "kinesis-output-stream"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.kinesis_analytics_role.arn
    bucket_arn         = aws_s3_bucket.analytics_bucket.arn
    buffer_size        = 5
    buffer_interval    = 300
    compression_format = "UNCOMPRESSED"
  }
}

# S3 Bucket for Firehose Output
resource "aws_s3_bucket" "analytics_bucket" {
  bucket = "kinesis-analytics-output-bucket"
}

# Kinesis Analytics V2 Application
resource "aws_kinesisanalyticsv2_application" "sql_application" {
  name                   = "kinesis-sql-application"
  runtime_environment    = "SQL-1_0"
  service_execution_role = aws_iam_role.kinesis_analytics_role.arn
  start_application      = true

  application_configuration {
    application_code_configuration {
      code_content {
        text_content = <<EOT
          CREATE OR REPLACE STREAM "DESTINATION_SQL_STREAM" (
            "column1" VARCHAR(8),
            "column2" DOUBLE
          );

          CREATE OR REPLACE PUMP "STREAM_PUMP" AS INSERT INTO "DESTINATION_SQL_STREAM"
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
}