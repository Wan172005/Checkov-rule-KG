provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create a Redshift Parameter Group with custom parameters
resource "aws_redshift_parameter_group" "custom" {
  name   = "custom-parameter-group"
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
    Environment = "Production"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Attach the custom parameter group
  cluster_parameter_group_name = aws_redshift_parameter_group.custom.name

  tags = {
    Environment = "Production"
  }
}

# Create a Redshift Event Subscription for the Parameter Group
resource "aws_redshift_event_subscription" "parameter_group_events" {
  name          = "parameter-group-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster-parameter-group"
  source_ids  = [aws_redshift_parameter_group.custom.name]

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  severity = "INFO"

  tags = {
    Environment = "Production"
  }
}