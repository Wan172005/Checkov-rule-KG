provider "aws" {
  region = "us-east-1"
}

# Create a custom Redshift parameter group
resource "aws_redshift_parameter_group" "example" {
  name   = "custom-parameter-group"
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

# Create an SNS topic for event notifications
resource "aws_sns_topic" "example" {
  name = "redshift-events-topic"
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "Admin1234"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  cluster_parameter_group_name = aws_redshift_parameter_group.example.name
}

# Create a Redshift event subscription
resource "aws_redshift_event_subscription" "example" {
  name          = "redshift-event-subscription"
  sns_topic_arn = aws_sns_topic.example.arn

  source_type = "cluster-parameter-group"
  source_ids  = [aws_redshift_parameter_group.example.name]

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