provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk
data "aws_iam_policy_document" "beanstalk_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["elasticbeanstalk.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "beanstalk_service_role" {
  name               = "beanstalk-service-role"
  assume_role_policy = data.aws_iam_policy_document.beanstalk_assume_role.json
}

resource "aws_iam_role_policy" "beanstalk_service_policy" {
  role = aws_iam_role.beanstalk_service_role.id

  policy = jsonencode({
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

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "web_app" {
  name        = "web-application"
  description = "Elastic Beanstalk application for deploying and scaling a web app"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 128
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Production"
    Project     = "WebApp"
  }
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "web_env" {
  name                = "web-app-env"
  application         = aws_elastic_beanstalk_application.web_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  tags = {
    Environment = "Production"
    Project     = "WebApp"
  }
}