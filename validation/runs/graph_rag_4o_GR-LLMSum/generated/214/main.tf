provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for MSK logging
resource "aws_s3_bucket" "msk_logging" {
  bucket = "msk-logging-bucket-example"
  acl    = "private"
}

# Create a CloudWatch log group for MSK logging
resource "aws_cloudwatch_log_group" "msk_logging" {
  name              = "/aws/msk/example-cluster"
  retention_in_days = 7
}

# Create an IAM role for MSK logging
resource "aws_iam_role" "msk_logging" {
  name = "msk-logging-role"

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

resource "aws_iam_policy" "msk_logging_policy" {
  name        = "msk-logging-policy"
  description = "Policy for MSK logging to S3 and CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:PutObject",
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "${aws_s3_bucket.msk_logging.arn}/*"
      },
      {
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Effect   = "Allow"
        Resource = "${aws_cloudwatch_log_group.msk_logging.arn}:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "msk_logging_attach" {
  role       = aws_iam_role.msk_logging.name
  policy_arn = aws_iam_policy.msk_logging_policy.arn
}

# Create a Kinesis Firehose Delivery Stream for MSK logging
resource "aws_kinesis_firehose_delivery_stream" "msk_logging" {
  name        = "msk-firehose-logging"
  destination = "s3"

  s3_configuration {
    role_arn           = aws_iam_role.msk_logging.arn
    bucket_arn         = aws_s3_bucket.msk_logging.arn
    buffering_size     = 5
    buffering_interval = 300
    compression_format = "GZIP"
  }
}

# Create an MSK cluster
resource "aws_msk_cluster" "example" {
  cluster_name           = "example-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      aws_subnet.subnet_az1.id,
      aws_subnet.subnet_az2.id,
      aws_subnet.subnet_az3.id,
    ]
    security_groups = [aws_security_group.msk_sg.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_encryption.arn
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
        log_group       = aws_cloudwatch_log_group.msk_logging.name
      }
      s3 {
        enabled         = true
        bucket          = aws_s3_bucket.msk_logging.bucket
      }
      firehose {
        enabled         = true
        delivery_stream = aws_kinesis_firehose_delivery_stream.msk_logging.name
      }
    }
  }
}

# Create a custom plugin for MSK Connect
resource "aws_mskconnect_custom_plugin" "debezium" {
  name     = "debezium-plugin"
  content_type = "ZIP"
  location {
    s3_bucket = aws_s3_bucket.msk_logging.bucket
    s3_key    = "debezium.zip"
  }
}

# Create an MSK Connect connector
resource "aws_mskconnect_connector" "example" {
  name                  = "example-connector"
  kafkaconnect_version  = "2.8.1"
  service_execution_role_arn = aws_iam_role.msk_logging.arn

  capacity {
    autoscaling {
      mcu_count        = 1
      min_worker_count = 1
      max_worker_count = 2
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

      vpc {
        security_groups = [aws_security_group.msk_sg.id]
        subnets         = [aws_subnet.subnet_az1.id, aws_subnet.subnet_az2.id, aws_subnet.subnet_az3.id]
      }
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

# Supporting resources: Subnets, Security Groups, and KMS Key
resource "aws_subnet" "subnet_az1" {
  # Define subnet details
}

resource "aws_subnet" "subnet_az2" {
  # Define subnet details
}

resource "aws_subnet" "subnet_az3" {
  # Define subnet details
}

resource "aws_security_group" "msk_sg" {
  # Define security group details
}

resource "aws_kms_key" "msk_encryption" {
  description = "KMS key for MSK encryption at rest"
}