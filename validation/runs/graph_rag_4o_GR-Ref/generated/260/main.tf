provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create a Redshift Parameter Group
resource "aws_redshift_parameter_group" "example" {
  name   = "example-parameter-group"
  family = "redshift-1.0"

  parameter {
    name  = "require_ssl"
    value = "true"
  }

  parameter {
    name  = "query_group"
    value = "example"
  }

  parameter {
    name  = "enable_user_activity_logging"
    value = "true"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier          = "example-cluster"
  database_name               = "exampledb"
  master_username             = "adminuser"
  master_password             = "SecurePassword123"
  node_type                   = "dc2.large"
  cluster_type                = "single-node"
  cluster_parameter_group_name = aws_redshift_parameter_group.example.name
}

# Create a Redshift Event Subscription
resource "aws_redshift_event_subscription" "example" {
  name          = "redshift-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster-parameter-group"
  source_ids  = [aws_redshift_parameter_group.example.name]

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  severity = "INFO"

  tags = {
    Name = "example-event-subscription"
  }
}