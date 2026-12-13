provider "aws" {
  region = "us-west-2"
}

resource "aws_sns_topic" "redshift_events" {
  name = "redshift-events-topic"
}

resource "aws_iam_role" "redshift_role" {
  name               = "redshift-s3-access-role"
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
      }
    ]
  })
}

resource "aws_iam_policy_attachment" "redshift_s3_access" {
  name       = "redshift-s3-access-attachment"
  roles      = [aws_iam_role.redshift_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

resource "aws_redshift_cluster" "example" {
  cluster_identifier      = "example-cluster"
  node_type               = "dc2.large"
  master_username         = "masteruser"
  master_password         = "P@ssword123"
  database_name           = "exampledb"
  port                    = 5439
  cluster_type            = "single-node"
  iam_roles               = [aws_iam_role.redshift_role.arn]
}

resource "aws_redshift_event_subscription" "example" {
  name                   = "redshift-event-subscription"
  sns_topic_arn         = aws_sns_topic.redshift_events.arn
  cluster_identifier     = aws_redshift_cluster.example.cluster_identifier
  enabled                = true
  event_categories       = ["configuration", "management"]
}