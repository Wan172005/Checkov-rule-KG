provider "aws" {
  region = "us-east-1"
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

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Create an SNS Topic for Event Notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-event-notifications"
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "SecurePass123!"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  cluster_parameter_group_name = aws_redshift_parameter_group.example.name

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}

# Create a Redshift Event Subscription
resource "aws_redshift_event_subscription" "example" {
  name          = "example-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster"
  source_ids  = [aws_redshift_cluster.example.id]

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  severity = "INFO"

  tags = {
    Environment = "production"
    ManagedBy   = "Terraform"
  }
}