provider "aws" {
  region = "us-east-1"
}

resource "aws_redshift_parameter_group" "example" {
  name   = "example-parameter-group"
  family = "redshift-1.0"

  parameter {
    name  = "enable_user_activity_logging"
    value = "true"
  }
}

resource "aws_sns_topic" "example" {
  name = "example-sns-topic"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  node_type         = "dc2.large"
  master_username   = "awsuser"
  master_password   = "Awsuser12345!"
  db_name           = "exampledb"
  cluster_type      = "single-node"
  number_of_nodes   = 1

  iam_roles = [aws_iam_role.redshift_role.arn]
  parameters = [aws_redshift_parameter_group.example.name]
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift-sns-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "redshift.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_role_policy" "redshift_policy" {
  name   = "redshift-sns-policy"
  role   = aws_iam_role.redshift_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = "sns:Publish"
        Resource = aws_sns_topic.example.arn
        Effect   = "Allow"
      },
    ]
  })
}

resource "aws_redshift_event_subscription" "example" {
  name            = "example-event-subscription"
  sns_topic_arn   = aws_sns_topic.example.arn
  source_type     = "parameter-group"
  source_arn      = aws_redshift_parameter_group.example.arn
  event_categories = ["Configuration", "User", "Log"]
  enabled         = true
}