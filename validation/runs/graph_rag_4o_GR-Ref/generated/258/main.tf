provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"

  tags = {
    Environment = "Production"
    Purpose     = "Redshift Event Notifications"
  }
}

# Create an AWS Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  tags = {
    Environment = "Production"
    Purpose     = "Data Warehouse"
  }
}

# Create an AWS Redshift Event Subscription
resource "aws_redshift_event_subscription" "example" {
  name          = "redshift-event-subscription"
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
    Environment = "Production"
    Purpose     = "Event Subscription"
  }
}