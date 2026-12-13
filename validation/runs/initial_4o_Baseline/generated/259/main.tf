provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "redshift_service_role" {
  name = "redshift_service_role"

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

resource "aws_redshift_cluster" "example" {
  cluster_identifier = "example-cluster"
  node_type         = "dc2.large"
  master_username   = "exampleuser"
  master_password   = "examplepassword"
  cluster_type      = "single-node"
  iam_roles         = [aws_iam_role.redshift_service_role.arn]

  parameter_group_name = aws_redshift_cluster_parameter_group.example.name
}

resource "aws_redshift_cluster_parameter_group" "example" {
  name       = "example-parameter-group"
  family     = "redshift-1.0"
  description = "Example parameter group for Redshift"

  parameter {
    name  = "work_mem"
    value = "1024"
  }

  parameter {
    name  = "effective_cache_size"
    value = "3072"
  }
}

resource "aws_eventbridge_rule" "redshift_event_rule" {
  name                = "redshift-event-notifications"
  event_pattern       = jsonencode({
    source = ["aws.redshift"]
    detail-type = ["AWS API Call via CloudTrail"]
    detail = {
      eventSource = ["redshift.amazonaws.com"]
      eventName  = ["CreateCluster", "ModifyCluster", "DeleteCluster"]
    }
  })
}

resource "aws_eventbridge_target" "redshift_event_target" {
  rule      = aws_eventbridge_rule.redshift_event_rule.name
  arn       = aws_lambda_function.notification_lambda.arn
}

resource "aws_lambda_function" "notification_lambda" {
  function_name = "RedshiftNotificationFunction"
  handler       = "index.handler"
  runtime       = "nodejs14.x"
  s3_bucket     = "your-s3-bucket"
  s3_key        = "your-lambda-deployment-package.zip"

  role = aws_iam_role.lambda_execution_role.arn

  environment = {
    REDSHIFT_EVENT_BUCKET = "your-s3-bucket"
  }
}

resource "aws_iam_role" "lambda_execution_role" {
  name = "lambda_execution_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "lambda_policy" {
  name   = "lambda_s3_policy"
  role   = aws_iam_role.lambda_execution_role.id

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action   = [
          "s3:PutObject",
          "s3:GetObject"
        ],
        Effect   = "Allow",
        Resource = "arn:aws:s3:::your-s3-bucket/*"
      },
      {
        Action   = "logs:*",
        Effect   = "Allow",
        Resource = "*"
      }
    ]
  })
}