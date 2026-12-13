provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for MSK Logs and Kinesis Firehose
resource "aws_s3_bucket" "msk_logs" {
  bucket = "msk-logs-bucket-example"
}

# CloudWatch Log Group for MSK Logs
resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "/aws/msk/example-cluster"
}

# IAM Role for MSK
resource "aws_iam_role" "msk_role" {
  name = "msk-role-example"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "kafka.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy" "msk_policy" {
  role = aws_iam_role.msk_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:PutObject", "s3:GetBucketLocation", "s3:ListBucket"],
        Effect   = "Allow",
        Resource = [aws_s3_bucket.msk_logs.arn, "${aws_s3_bucket.msk_logs.arn}/*"]
      },
      {
        Action   = ["logs:CreateLogStream", "logs:PutLogEvents"],
        Effect   = "Allow",
        Resource = aws_cloudwatch_log_group.msk_log_group.arn
      }
    ]
  })
}

# MSK Cluster
resource "aws_msk_cluster" "example" {
  cluster_name           = "example-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      "subnet-abc123", # Replace with actual subnet IDs
      "subnet-def456",
      "subnet-ghi789"
    ]
    security_groups = ["sg-0123456789abcdef"] # Replace with actual security group ID
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/your-kms-key-id" # Replace with actual KMS key ARN
  }

  open_monitoring {
    prometheus {
      jmx_exporter {
        enabled_in_broker = true
      }
      node_exporter {
        enabled_in_broker = true
      }
    }
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled         = true
        log_group       = aws_cloudwatch_log_group.msk_log_group.name
      }
      s3 {
        enabled      = true
        bucket       = aws_s3_bucket.msk_logs.bucket
        prefix       = "msk-logs/"
      }
    }
  }
}

# IAM Role for Kinesis Firehose
resource "aws_iam_role" "firehose_role" {
  name = "firehose-role-example"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "firehose.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy" "firehose_policy" {
  role = aws_iam_role.firehose_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:PutObject", "s3:GetBucketLocation", "s3:ListBucket"],
        Effect   = "Allow",
        Resource = [aws_s3_bucket.msk_logs.arn, "${aws_s3_bucket.msk_logs.arn}/*"]
      }
    ]
  })
}

# Kinesis Firehose Delivery Stream
resource "aws_kinesis_firehose_delivery_stream" "example" {
  name        = "example-firehose"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.firehose_role.arn
    bucket_arn         = aws_s3_bucket.msk_logs.arn
    buffering_size     = 5
    buffering_interval = 300
    compression_format = "GZIP"
  }
}

# IAM Role for MSK Connect
resource "aws_iam_role" "msk_connect_role" {
  name = "msk-connect-role-example"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "kafkaconnect.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_role_policy" "msk_connect_policy" {
  role = aws_iam_role.msk_connect_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject", "s3:ListBucket"],
        Effect   = "Allow",
        Resource = [aws_s3_bucket.msk_logs.arn, "${aws_s3_bucket.msk_logs.arn}/*"]
      }
    ]
  })
}

# MSK Connect Custom Plugin
resource "aws_mskconnect_custom_plugin" "debezium" {
  name     = "debezium-plugin"
  content_type = "ZIP"
  location {
    s3_bucket = aws_s3_bucket.msk_logs.bucket
    s3_key    = "debezium.zip" # Ensure the file is uploaded to this location
  }
}

# MSK Connect Connector
resource "aws_mskconnect_connector" "example" {
  name                  = "example-connector"
  kafkaconnect_version  = "2.8.1"
  service_execution_role_arn = aws_iam_role.msk_connect_role.arn

  capacity {
    provisioned_capacity {
      worker_count = 2
    }
  }

  connector_configuration = {
    "connector.class" = "io.debezium.connector.mysql.MySqlConnector"
    "tasks.max"       = "1"
    "topics"          = "example-topic"
  }

  kafka_cluster {
    apache_kafka_cluster {
      bootstrap_servers = aws_msk_cluster.example.bootstrap_brokers_tls
    }
  }

  kafka_cluster_client_authentication {
    authentication_type = "NONE"
  }

  kafka_cluster_encryption_in_transit {
    encryption_type = "TLS"
  }

  plugin {
    custom_plugin {
      arn      = aws_mskconnect_custom_plugin.debezium.arn
      revision = aws_mskconnect_custom_plugin.debezium.latest_revision
    }
  }
}