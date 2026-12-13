provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk
resource "aws_iam_role" "beanstalk_service" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy for Elastic Beanstalk
resource "aws_iam_policy" "beanstalk_service_policy" {
  name        = "beanstalk-service-policy"
  description = "Policy for Elastic Beanstalk to manage resources"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "ec2:*",
          "elasticloadbalancing:*",
          "autoscaling:*",
          "cloudwatch:*",
          "s3:*",
          "sns:*",
          "cloudformation:*",
          "rds:*",
          "dynamodb:*",
          "logs:*"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach Policy to Role
resource "aws_iam_role_policy_attachment" "beanstalk_service_attach" {
  role       = aws_iam_role.beanstalk_service.name
  policy_arn = aws_iam_policy.beanstalk_service_policy.arn
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "web_app" {
  name        = "web-application"
  description = "Elastic Beanstalk application for a web app"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 128
    delete_source_from_s3 = true
  }
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "web_app_env" {
  name                = "web-app-env"
  application         = aws_elastic_beanstalk_application.web_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Node.js 14" # Example stack for Node.js
}