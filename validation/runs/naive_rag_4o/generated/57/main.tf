provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "kinesis_analytics_role" {
  name               = "KinesisAnalyticsRole"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "kinesisanalytics.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_policy" "kinesis_analytics_policy" {
  name        = "KinesisAnalyticsPolicy"
  description = "Policy for Kinesis Analytics Application to access Kinesis Stream"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "kinesis:DescribeStream",
        "kinesis:GetRecords",
        "kinesis:GetShardIterator",
        "kinesis:ListShards",
        "kinesis:ListStreams"
      ],
      "Resource": "*"
    },
    {
      "Effect": "Allow",
      "Action": [
        "cloudwatch:PutMetricData"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "kinesis_analytics_policy_attachment" {
  role       = aws_iam_role.kinesis_analytics_role.name
  policy_arn = aws_iam_policy.kinesis_analytics_policy.arn
}

resource "aws_kinesis_stream" "input_stream" {
  name             = "InputStream"
  shard_count      = 1
  retention_period = 24
}

resource "aws_kinesis_analytics_application" "analytics_app" {
  name        = "BasicKinesisAnalyticsApp"
  description = "A basic Kinesis Analytics Application with an input Kinesis stream"

  inputs {
    name_prefix = "InputStreamPrefix"

    kinesis_stream {
      resource_arn = aws_kinesis_stream.input_stream.arn
      role_arn     = aws_iam_role.kinesis_analytics_role.arn
    }

    schema {
      record_format {
        record_format_type = "JSON"
      }

      record_columns {
        name = "column1"
        sql_type = "VARCHAR(64)"
        mapping = "$.column1"
      }

      record_columns {
        name = "column2"
        sql_type = "INTEGER"
        mapping = "$.column2"
      }
    }

    starting_position_configuration {
      starting_position = "NOW"
    }
  }

  start_application = true
}