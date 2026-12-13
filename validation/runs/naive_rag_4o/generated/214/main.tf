provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "msk_logs_bucket" {
  bucket = "msk-logs-bucket"
}

resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "msk-log-group"
}

resource "aws_kinesis_firehose_delivery_stream" "msk_firehose_stream" {
  name        = "msk-firehose-stream"
  destination = "s3"

  s3_configuration {
    bucket_arn = aws_s3_bucket.msk_logs_bucket.arn
    role_arn   = aws_iam_role.firehose_role.arn
  }

  cloudwatch_logging_options {
    enabled   = true
    log_group = aws_cloudwatch_log_group.msk_log_group.name
  }
}

resource "aws_iam_role" "firehose_role" {
  name = "firehose-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "firehose.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "firehose_policy" {
  name        = "firehose-policy"
  description = "Policy for Firehose to access S3 and CloudWatch"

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
        Resource = [
          aws_s3_bucket.msk_logs_bucket.arn,
          "${aws_s3_bucket.msk_logs_bucket.arn}/*"
        ]
      },
      {
        Action = [
          "logs:PutLogEvents",
          "logs:CreateLogStream"
        ]
        Effect   = "Allow"
        Resource = aws_cloudwatch_log_group.msk_log_group.arn
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "firehose_policy_attachment" {
  role       = aws_iam_role.firehose_role.name
  policy_arn = aws_iam_policy.firehose_policy.arn
}

resource "aws_msk_cluster" "msk_cluster" {
  cluster_name          = "msk-cluster"
  kafka_version         = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type   = "kafka.m5.large"
    client_subnets  = ["subnet-12345678", "subnet-23456789", "subnet-34567890"]
    security_groups = ["sg-12345678"]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/abcd1234-abcd-1234-abcd-1234abcd1234"
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_log_group.name
      }
      s3 {
        enabled = true
        bucket  = aws_s3_bucket.msk_logs_bucket.bucket
        prefix  = "msk-logs/"
      }
      firehose {
        enabled          = true
        delivery_stream  = aws_kinesis_firehose_delivery_stream.msk_firehose_stream.name
      }
    }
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
}

resource "aws_s3_bucket_object" "debezium_plugin" {
  bucket = aws_s3_bucket.msk_logs_bucket.bucket
  key    = "debezium.zip"
  source = "path/to/debezium.zip"
}

resource "aws_mskconnect_custom_plugin" "debezium_plugin" {
  name     = "debezium-plugin"
  content_type = "ZIP"
  location {
    s3_bucket = aws_s3_bucket.msk_logs_bucket.bucket
    s3_key    = aws_s3_bucket_object.debezium_plugin.key
  }
}

resource "aws_mskconnect_connector" "msk_connector" {
  name               = "msk-connector"
  kafka_cluster {
    apache_kafka_cluster {
      bootstrap_servers = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls
      vpc {
        subnets         = ["subnet-12345678", "subnet-23456789", "subnet-34567890"]
        security_groups = ["sg-12345678"]
      }
    }
  }

  plugin {
    custom_plugin {
      arn      = aws_mskconnect_custom_plugin.debezium_plugin.arn
      revision = aws_mskconnect_custom_plugin.debezium_plugin.revision
    }
  }

  connector_configuration = {
    "connector.class" = "io.debezium.connector.mysql.MySqlConnector"
    "tasks.max"        = "1"
    "database.hostname" = "mysql-host"
    "database.port"     = "3306"
    "database.user"     = "mysql-user"
    "database.password" = "mysql-password"
    "database.server.id" = "184054"
    "database.server.name" = "dbserver1"
    "database.whitelist" = "inventory"
    "database.history.kafka.bootstrap.servers" = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls
    "database.history.kafka.topic" = "schema-changes.inventory"
  }
}