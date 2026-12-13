provider "aws" {
  region = "us-west-2"
}

resource "aws_msk_cluster" "example" {
  cluster_name = "example-cluster"
  kafka_version = "2.8.1"
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large"
    client_subnets = ["subnet-0bb1c79de3EXAMPLE", "subnet-0bb1c79de4EXAMPLE"]
    security_groups = ["sg-0bb1c79de5EXAMPLE"]
    configuration_info {
      arn = aws_msk_configuration.example.id
      revision = aws_msk_configuration.example.latest_revision
    }
  }

  encryption_info {
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster = true
    }
  }

  enhanced_monitoring = "PER_BROKER"

  tags = {
    Name = "example-msk-cluster"
  }
}

resource "aws_msk_configuration" "example" {
  name = "example-configuration"
  kafka_versions = ["2.8.1"]

  server_properties = <<EOF
auto.create.topics.enable = false
listeners = CONCATENATE://0.0.0.0:9092
listener.security.protocol.map = PLAINTEXT:PLAINTEXT
jmx.exporter.enabled = true
jmx.exporter.port = 9404
node.exporter.enabled = true
node.exporter.port = 9100
EOF
}

output "cluster_arn" {
  value = aws_msk_cluster.example.arn
}

output "bootstrap_brokers" {
  value = aws_msk_cluster.example.bootstrap_brokers
}