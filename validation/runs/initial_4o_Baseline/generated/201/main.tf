provider "aws" {
  region = "us-east-1"
}

resource "aws_msk_cluster" "example" {
  cluster_name    = "example-cluster"
  kafka_version   = "2.8.0" # specify the Kafka version
  number_of_broker_nodes = 3

  broker_node_group_info {
    instance_type = "kafka.m5.large" # specify instance type
    client_subnets = ["subnet-abcdefgh", "subnet-ijklmnop", "subnet-qrstuvwx"] # replace with valid subnet IDs
    ebs_volume_size = 100 # size in GiB
    storage_info {
      ebs_storage_info {
        volume_size = 100
      }
    }
  }

  encryption_info {
    encryption_at_rest_kms_key_id = "alias/aws/kafka" # specify KMS key ARN if needed
    enforced_in_transit_encryption = true
  }

  logging_info {
    broker_logs {
      cloud_watch_logs {
        enabled = true
        log_group = "example-log-group"
        log_stream = "example-log-stream"
      }
    }
  }

  tags = {
    Name = "example-msk-cluster"
  }
}