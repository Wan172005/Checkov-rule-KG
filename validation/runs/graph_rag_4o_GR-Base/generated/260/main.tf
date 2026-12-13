provider "aws" {
  region = "us-east-1"
}

# Create an AWS Redshift Parameter Group
resource "aws_redshift_parameter_group" "example" {
  name   = "example-parameter-group"
  family = "redshift-1.0"

  parameter {
    name  = "require_ssl"
    value = "true"
  }

  parameter {
    name  = "enable_user_activity_logging"
    value = "true"
  }

  tags = {
    Name = "example-parameter-group"
  }
}

# Create an AWS SNS Topic
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create an AWS Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"
  cluster_parameter_group_name = aws_redshift_parameter_group.example.name

  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create an AWS Redshift Event Subscription
resource "aws_redshift_event_subscription" "example" {
  name          = "example-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster"
  source_ids  = [aws_redshift_cluster.example.id]

  severity = "INFO"

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  tags = {
    Name = "example-event-subscription"
  }
}