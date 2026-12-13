provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_log_group" "msk_log_group" {
  name = "msk_log_group"
}

resource "aws_s3_bucket" "msk_data_bucket" {
  bucket = "msk-data-bucket-${var.bucket_suffix}"
}

resource "aws_kinesis_firehose_delivery_stream" "msk_firehose" {
  name        = "msk-firehose"
  destination = "s3"

  s3_destination_configuration {
    bucket_arn     = aws_s3_bucket.msk_data_bucket.arn
    buffering_interval = 300
    buffering_size = 5
    compression_format = "UNCOMPRESSED"
  }
}

resource "aws_msk_cluster" "msk_cluster" {
  cluster_name  = "msk-cluster"
  kafka_version = "2.8.1"

  number_of_broker_nodes = 3

  broker_node_group_info {
    client_subnets = ["subnet-12345678", "subnet-87654321"]
    instance_type  = "kafka.m5.large"

    ebs_volume_size = 100
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_kms_key.arn
    enabled                         = true
  }

  client_authentication {
    unauthenticated             = true
    sasl             {
      iam             = true
    }
  }
  
  tags = {
    Environment = "production"
  }
}

resource "aws_kms_key" "msk_kms_key" {
  description = "KMS key for MSK encryption at rest"
}

resource "aws_msk_connect_custom_plugin" "debezium_plugin" {
  name = "debezium-custom-plugin"
  
  s3_bucket = aws_s3_bucket.msk_data_bucket.bucket
  s3_key    = "debezium.zip"
}

resource "aws_msk_connect_connector" "debezium_connector" {
  name      = "debezium-connector"
  kafka_cluster {
    apache_kafka_cluster_arn = aws_msk_cluster.msk_cluster.arn
    connection_arn          = aws_msk_cluster.msk_cluster.cloudwatch_logs_role_arn
  }

  # Assuming the connector configuration you need
  connector_configuration = <<EOT
  {
    "key.converter": "org.apache.kafka.connect.json.JsonConverter",
    "value.converter": "org.apache.kafka.connect.json.JsonConverter",
    ...
  }
  EOT

  # Reference to the custom plugin created above
  custom_plugin {
    custom_plugin_arn = aws_msk_connect_custom_plugin.debezium_plugin.arn
  }
}

variable "bucket_suffix" {
  description = "Suffix for the S3 bucket name"
  type        = string
  default     = "example"
}