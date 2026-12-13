provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk
data "aws_iam_policy_document" "elastic_beanstalk_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["elasticbeanstalk.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "elastic_beanstalk_role" {
  name               = "elastic_beanstalk_role"
  assume_role_policy = data.aws_iam_policy_document.elastic_beanstalk_assume_role.json

  tags = {
    Environment = "Production"
  }
}

resource "aws_iam_role_policy" "elastic_beanstalk_policy" {
  role = aws_iam_role.elastic_beanstalk_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:*",
          "ec2:*",
          "elasticloadbalancing:*",
          "autoscaling:*",
          "cloudwatch:*",
          "logs:*",
          "cloudformation:*",
          "iam:PassRole"
        ]
        Resource = "*"
      }
    ]
  })
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "web_app" {
  name        = "web-app"
  description = "Elastic Beanstalk application for a web application"

  tags = {
    Environment = "Production"
  }
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "web_env" {
  name                = "web-env"
  application         = aws_elastic_beanstalk_application.web_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  tags = {
    Environment = "Production"
  }
}