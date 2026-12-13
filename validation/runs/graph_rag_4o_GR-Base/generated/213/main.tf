provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "vpc" {
  cidr_block = "192.168.0.0/22"
}

# Get available availability zones
data "aws_availability_zones" "azs" {
  state = "available"
}

# Create subnets
resource "aws_subnet" "subnet_az1" {
  availability_zone = data.aws_availability_zones.azs.names[0]
  cidr_block        = "192.168.0.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az2" {
  availability_zone = data.aws_availability_zones.azs.names[1]
  cidr_block        = "192.168.1.0/24"
  vpc_id            = aws_vpc.vpc.id
}

resource "aws_subnet" "subnet_az3" {
  availability_zone = data.aws_availability_zones.azs.names[2]
  cidr_block        = "192.168.2.0/24"
  vpc_id            = aws_vpc.vpc.id
}

# Create a security group
resource "aws_security_group" "sg" {
  vpc_id = aws_vpc.vpc.id
}

# Create an S3 bucket for the custom plugin
resource "aws_s3_bucket" "plugin_bucket" {
  bucket = "msk-custom-plugin-bucket"
}

resource "aws_s3_bucket_object" "plugin_file" {
  bucket = aws_s3_bucket.plugin_bucket.id
  key    = "my-connector.zip"
  source = "path/to/my-connector.zip" # Replace with the actual path to the file
}

# Create an IAM role for MSK Connect
data "aws_iam_policy_document" "msk_connect_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["kafkaconnect.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "msk_connect_role" {
  name               = "msk-connect-role"
  assume_role_policy = data.aws_iam_policy_document.msk_connect_assume_role.json
}

resource "aws_iam_policy" "msk_connect_policy" {
  name        = "msk-connect-policy"
  description = "Policy for MSK Connect to access resources"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Resource = [
          aws_s3_bucket.plugin_bucket.arn,
          "${aws_s3_bucket.plugin_bucket.arn}/*"
        ]
      },
      {
        Effect   = "Allow"
        Action   = ["kafka:Connect", "kafka:DescribeCluster"]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "msk_connect_policy_attachment" {
  role       = aws_iam_role.msk_connect_role.name
  policy_arn = aws_iam_policy.msk_connect_policy.arn
}

# Create an MSK cluster
resource "aws_msk_cluster" "msk_cluster" {
  cluster_name           = "example-msk-cluster"
  kafka_version          = "3.2.0"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = [
      aws_subnet.subnet_az1.id,
      aws_subnet.subnet_az2.id,
      aws_subnet.subnet_az3.id,
    ]
    storage_info {
      ebs_storage_info {
        volume_size = 1000
      }
    }
    security_groups = [aws_security_group.sg.id]
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = aws_kms_key.kms.arn
  }

  logging_info {
    broker_logs {
      cloudwatch_logs {
        enabled   = true
        log_group = aws_cloudwatch_log_group.msk_logs.name
      }
    }
  }

  tags = {
    Name = "example-msk-cluster"
  }
}

# Create a CloudWatch log group for MSK
resource "aws_cloudwatch_log_group" "msk_logs" {
  name = "msk-cluster-logs"
}

# Create a KMS key for encryption
resource "aws_kms_key" "kms" {
  description = "KMS key for MSK encryption"
}

# Create an MSK Connect custom plugin
resource "aws_mskconnect_custom_plugin" "custom_plugin" {
  name        = "example-custom-plugin"
  content_type = "ZIP"
  location {
    s3 {
      bucket_arn = aws_s3_bucket.plugin_bucket.arn
      file_key   = aws_s3_bucket_object.plugin_file.key
    }
  }
}

# Create an MSK Connect connector
resource "aws_mskconnect_connector" "connector" {
  name                 = "example-connector"
  kafkaconnect_version = "2.7.1"

  capacity {
    autoscaling {
      mcu_count        = 1
      min_worker_count = 1
      max_worker_count = 2

      scale_in_policy {
        cpu_utilization_percentage = 20
      }

      scale_out_policy {
        cpu_utilization_percentage = 80
      }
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
        security_groups = [aws_security_group.sg.id]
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