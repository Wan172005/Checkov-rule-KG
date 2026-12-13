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
  role = aws_iam_role.beanstalk_service_role.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "elasticbeanstalk:*",
          "ec2:*",
          "s3:*",
          "cloudwatch:*",
          "autoscaling:*",
          "elasticloadbalancing:*",
          "rds:*",
          "sns:*",
          "logs:*"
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

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 50
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Production"
  }
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "web_app_env" {
  name                = "web-app-env"
  application         = aws_elastic_beanstalk_application.web_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MinSize"
    value     = "1"
  }

  setting {
    namespace = "aws:autoscaling:asg"
    name      = "MaxSize"
    value     = "5"
  }

  tags = {
    Environment = "Production"
  }
}