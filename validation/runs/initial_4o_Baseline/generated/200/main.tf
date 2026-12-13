provider "aws" {
  region = "us-east-1"
}

resource "aws_msk_cluster" "example" {
  cluster_name           = "example-cluster"
  kafka_version          = "2.8.1"
  number_of_broker_nodes = 3

  enhanced_monitoring = "PER_BROKER"

  broker_node_group_info {
    client_subnet_ids = ["subnet-0abcd123", "subnet-1abcd123", "subnet-2abcd123"]

    instance_type = "kafka.m5.large"

    ebs_volume_size = 100

    storage_info {
      ebs_storage_info {
        volume_size = 1000
        volume_type = "gp2"
      }
    }
  }

  encryption_info {
    encryption_at_rest_kms_key_arn = "arn:aws:kms:us-east-1:123456789012:key/your-key-id"
    encryption_in_transit {
      client_broker = "TLS"
      in_cluster   = true
    }
  }

  tags = {
    Name = "example-msk-cluster"
  }
}