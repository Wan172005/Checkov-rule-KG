provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the custom plugin zip file
resource "aws_s3_bucket" "msk_plugin_bucket" {
  bucket = "msk-plugin-bucket-${random_string.suffix.id}"
}

resource "aws_s3_object" "msk_plugin_zip" {
  bucket = aws_s3_bucket.msk_plugin_bucket.id
  key    = "my-connector.zip"
  source = "path/to/my-connector.zip" # Replace with the actual path to the zip file
}

resource "random_string" "suffix" {
  length  = 8
  special = false
}

# Create an IAM role for MSK Connect
resource "aws_iam_role" "msk_connect_role" {
  name = "msk-connect-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "kafkaconnect.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_policy" "msk_connect_policy" {
  name        = "msk-connect-policy"
  description = "Policy for MSK Connect to access resources"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.msk_plugin_bucket.arn,
          "${aws_s3_bucket.msk_plugin_bucket.arn}/*"
        ]
      },
      {
        Action   = [
          "kafka-cluster:Connect",
          "kafka-cluster:DescribeCluster",
          "kafka-cluster:DescribeClusterOperation",
          "kafka-cluster:DescribeConfiguration"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "msk_connect_policy_attachment" {
  role       = aws_iam_role.msk_connect_role.name
  policy_arn = aws_iam_policy.msk_connect_policy.arn
}

# Create the MSK Cluster
resource "aws_msk_cluster" "msk_cluster" {
  cluster_name           = "example-msk-cluster"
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
    encryption_at_rest_kms_key_arn = aws_kms_key.msk_kms.arn

    encryption_in_transit {
      client_broker = "TLS"
      in_cluster    = true
    }
  }
}

# Create the MSK Connect Custom Plugin
resource "aws_mskconnect_custom_plugin" "custom_plugin" {
  name        = "example-custom-plugin"
  content_type = "ZIP"
  location {
    s3 {
      bucket_arn = aws_s3_bucket.msk_plugin_bucket.arn
      file_key   = aws_s3_object.msk_plugin_zip.key
    }
  }
}

# Create the MSK Connect Connector
resource "aws_mskconnect_connector" "connector" {
  name                = "example-connector"
  kafkaconnect_version = "2.8.1"

  capacity {
    autoscaling {
      mcu_count        = 1
      min_worker_count = 1
      max_worker_count = 2
    }
  }

  connector_configuration = {
    "connector.class" = "com.github.jcustenborder.kafka.connect.simulator.SimulatorSinkConnector"
    "tasks.max"       = "1"
    "topics"          = "example-topic"
  }

  kafka_cluster {
    apache_kafka_cluster {
      bootstrap_servers = aws_msk_cluster.msk_cluster.bootstrap_brokers_tls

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
      arn      = aws_mskconnect_custom_plugin.custom_plugin.arn
      revision = aws_mskconnect_custom_plugin.custom_plugin.latest_revision
    }
  }

  service_execution_role_arn = aws_iam_role.msk_connect_role.arn
}

# Supporting resources: Subnets, Security Groups, and KMS Key
resource "aws_subnet" "subnet_az1" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.1.0/24"
  availability_zone = "us-east-1a"
}

resource "aws_subnet" "subnet_az2" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.2.0/24"
  availability_zone = "us-east-1b"
}

resource "aws_subnet" "subnet_az3" {
  vpc_id     = aws_vpc.example.id
  cidr_block = "10.0.3.0/24"
  availability_zone = "us-east-1c"
}

resource "aws_security_group" "msk_sg" {
  name_prefix = "msk-sg-"
  vpc_id      = aws_vpc.example.id
}

resource "aws_kms_key" "msk_kms" {
  description = "KMS key for MSK encryption"
}

resource "aws_vpc" "example" {
  cidr_block = "10.0.0.0/16"
}