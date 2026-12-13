provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk Application Lifecycle
resource "aws_iam_role" "beanstalk_service" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for Elastic Beanstalk Application Lifecycle
resource "aws_iam_role_policy" "beanstalk_service_policy" {
  name   = "beanstalk-service-policy"
  role   = aws_iam_role.beanstalk_service.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:ListBucket",
          "s3:PutObject"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = [
          "elasticbeanstalk:DeleteApplicationVersion",
          "elasticbeanstalk:DescribeApplicationVersions"
        ]
        Resource = "*"
      }
    ]
  })
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "example" {
  name        = "example-beanstalk-app"
  description = "An example Elastic Beanstalk application with version lifecycle management."

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 50
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Production"
    Project     = "ExampleApp"
  }
}