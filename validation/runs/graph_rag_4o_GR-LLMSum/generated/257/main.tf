provider "aws" {
  region = "us-east-1"
}

# Create an SNS topic for Redshift event notifications
resource "aws_sns_topic" "redshift_events" {
  name = "redshift-event-notifications"
}

# Create an IAM role for Redshift to publish to the SNS topic
resource "aws_iam_role" "redshift_sns_role" {
  name = "redshift-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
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
        Action = "sns:Publish"
        Effect = "Allow"
        Resource = aws_sns_topic.redshift_events.arn
      }
    ]
  })
}

# Create the Redshift cluster
resource "aws_redshift_cluster" "example" {
  cluster_identifier = "tf-redshift-cluster"
  database_name      = "mydb"
  master_username    = "exampleuser"
  master_password    = "Mustbe8characters"
  node_type          = "dc2.large"
  cluster_type       = "single-node"

  # Attach the IAM role to the Redshift cluster
  iam_roles = [aws_iam_role.redshift_sns_role.arn]
}

# Create a Redshift event subscription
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
    Name = "redshift-event-subscription"
  }
}