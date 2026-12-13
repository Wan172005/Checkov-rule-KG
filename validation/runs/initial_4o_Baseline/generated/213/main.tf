provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "msk_vpc" {
  cidr_block = "10.0.0.0/16"
}

resource "aws_subnet" "msk_subnet" {
  count = 3
  vpc_id = aws_vpc.msk_vpc.id
  cidr_block = cidrsubnet(aws_vpc.msk_vpc.cidr_block, 8, count.index)
  availability_zone = element(data.aws_availability_zones.available.names, count.index)
}

data "aws_availability_zones" "available" {}

resource "aws_iam_role" "msk_connect_role" {
  name = "msk_connect_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "kafka-connect.us-east-1.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_policy" "msk_connect_policy" {
  name        = "msk_connect_policy"
  description = "Policy for MSK Connect to interact with MSK and S3"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "kafka:GetBootstrapBrokers",
          "kafka:DescribeCluster",
          "kafka:DescribeConnector",
          "kafka:ListConnectors"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = "arn:aws:s3:::your-bucket-name/*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "attach_policy" {
  role       = aws_iam_role.msk_connect_role.name
  policy_arn = aws_iam_policy.msk_connect_policy.arn
}

resource "aws_msk_cluster" "example" {
  cluster_name            = "example-cluster"
  kafka_version           = "2.6.1"
  number_of_broker_nodes  = 3

  enhanced_monitoring     = "PER_CLUSTER"
  broker_node_group_info {
    instance_type = "kafka.m5.large"
    security_groups = [aws_security_group.msk_security_group.id]
    client_subnets = aws_subnet.msk_subnet[*].id
  }
}

resource "aws_security_group" "msk_security_group" {
  vpc_id = aws_vpc.msk_vpc.id

  ingress {
    from_port   = 9092
    to_port     = 9092
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_mskconnect_custom_plugin" "debezium_plugin" {
  name        = "debezium-custom-plugin"
  server_url  = "s3://your-bucket-name/debezium.zip"
  role_arn    = aws_iam_role.msk_connect_role.arn
  description = "Debezium custom plugin for MSK Connect"
}

resource "aws_mskconnect_connector" "debezium_connector" {
  name           = "debezium-connector"
  kafka_cluster {
    apache_kafka_cluster_arn = aws_msk_cluster.example.arn
    client_security_group_arns = [aws_security_group.msk_security_group.id]
  }

  capacity {
    provisioned_capacity {
      mcu_count = 1
    }
  }

  plugin {
    custom_plugin_arn = aws_mskconnect_custom_plugin.debezium_plugin.arn
  }

  source {
    type = "CUSTOM" # Change according to your source type
  }
}