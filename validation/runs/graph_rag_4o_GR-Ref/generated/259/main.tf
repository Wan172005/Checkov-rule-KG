provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create a Redshift parameter group with example parameters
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

  tags = {
    Environment = "production"
  }
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "ExamplePassword1" # Ensure this meets Redshift's password requirements
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Associate the parameter group with the cluster
  cluster_parameter_group_name = aws_redshift_parameter_group.example.name

  tags = {
    Environment = "production"
  }
}

# Create a Redshift event subscription for the parameter group
resource "aws_redshift_event_subscription" "example" {
  name          = "example-event-subscription"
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
    Environment = "production"
  }
}