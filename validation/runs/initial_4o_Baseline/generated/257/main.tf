provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "redshift_role" {
  name = "redshift_role"
  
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

resource "aws_sns_topic" "redshift_notifications" {
  name = "redshift-notifications"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  database_name     = "mydb"
  master_username    = "myuser"
  master_password    = "mypassword"
  node_type         = "dc2.large"
  cluster_type      = "single-node"
  iam_roles         = [aws_iam_role.redshift_role.arn]

  notification_topic_arn = aws_sns_topic.redshift_notifications.arn

  tags = {
    Name = "ExampleRedshiftCluster"
  }
}

resource "aws_sns_topic_subscription" "redshift_subscription" {
  topic_arn = aws_sns_topic.redshift_notifications.arn
  protocol  = "email" // Change to appropriate protocol
  endpoint  = "example@example.com" // Update with your email address
}