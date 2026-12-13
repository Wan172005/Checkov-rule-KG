provider "aws" {
  region = "us-east-1"
}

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
    Name = "example-parameter-group"
  }
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier          = "example-cluster"
  database_name               = "exampledb"
  master_username             = "admin"
  master_password             = "Password123!"
  node_type                   = "dc2.large"
  number_of_nodes             = 2
  cluster_parameter_group_name = aws_redshift_parameter_group.example.name
  automated_snapshot_retention_period = 1
  port                        = 5439

  tags = {
    Name = "example-cluster"
  }
}

resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"

  tags = {
    Name = "redshift-events-topic"
  }
}

resource "aws_redshift_event_subscription" "example" {
  name          = "redshift-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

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
    Name = "redshift-event-subscription"
  }
}