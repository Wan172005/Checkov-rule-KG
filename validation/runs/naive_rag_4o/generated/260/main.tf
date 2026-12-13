provider "aws" {
  region = "us-east-1"
}

# Create an SNS Topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create an IAM Role for Redshift to publish to SNS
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

# Attach a policy to the IAM Role to allow publishing to SNS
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

# Create a Redshift Parameter Group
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

  parameter {
    name  = "query_group"
    value = "example"
  }
}

# Create a Redshift Cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPassword123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Attach the custom parameter group
  parameter_group_name = aws_redshift_parameter_group.custom.name

  # Associate the IAM role for SNS publishing
  iam_roles = [aws_iam_role.redshift_sns_role.arn]
}

# Create a Redshift Event Subscription
resource "aws_redshift_event_subscription" "parameter_group_events" {
  name          = "parameter-group-event-sub"
  sns_topic_arn = aws_sns_topic.redshift_events.arn

  source_type = "cluster-parameter-group"
  source_ids  = [aws_redshift_parameter_group.custom.name]

  severity = "INFO"

  event_categories = [
    "configuration",
    "management",
    "monitoring",
    "security",
  ]

  tags = {
    Name = "parameter-group-event-subscription"
  }
}