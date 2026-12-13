provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

# Create an IAM role for Redshift to publish to the SNS topic
resource "aws_iam_role" "redshift_sns_role" {
  name = "redshift-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role to allow publishing to the SNS topic
resource "aws_iam_role_policy" "redshift_sns_policy" {
  name   = "redshift-sns-policy"
  role   = aws_iam_role.redshift_sns_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "sns:Publish"
        Resource = aws_sns_topic.redshift_events.arn
      }
    ]
  })
}

# Create a Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name      = "exampledb"
  master_username    = "adminuser"
  master_password    = "AdminPassword123"
  node_type          = "dc2.large"
  cluster_type       = "single-node"
  port               = 5439

  # Associate the IAM role with the Redshift cluster
  iam_roles = [aws_iam_role.redshift_sns_role.arn]

  tags = {
    Name = "example-cluster"
  }
}

# Create a Redshift event subscription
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