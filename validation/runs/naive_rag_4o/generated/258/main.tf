# Configure the AWS provider
provider "aws" {
  region = "us-east-1" # Specify the desired AWS region
}

# Create an AWS Redshift Cluster
resource "aws_redshift_cluster" "default" {
  cluster_identifier = "example-redshift-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPassword123" # Replace with a secure password
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Optional: Tags for the cluster
  tags = {
    Name = "example-redshift-cluster"
  }
}

# Create an AWS SNS Topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create an IAM Role for Redshift to publish to the SNS Topic
resource "aws_iam_role" "redshift_sns_role" {
  name = "redshift-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
      }
    ]
  })
}

# Attach a policy to the IAM Role to allow publishing to the SNS Topic
resource "aws_iam_role_policy" "redshift_sns_policy" {
  name   = "redshift-sns-policy"
  role   = aws_iam_role.redshift_sns_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "sns:Publish"
        Effect   = "Allow"
        Resource = aws_sns_topic.redshift_events.arn
      }
    ]
  })
}

# Create an AWS Redshift Event Subscription
resource "aws_redshift_event_subscription" "default" {
  name          = "redshift-event-subscription"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster"
  source_ids  = [aws_redshift_cluster.default.id]

  severity = "INFO"

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  enabled = true

  # Optional: Tags for the event subscription
  tags = {
    Name = "example-redshift-event-subscription"
  }
}