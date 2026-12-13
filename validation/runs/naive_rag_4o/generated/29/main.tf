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
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

# IAM Policy Attachment for Elastic Beanstalk Service Role
resource "aws_iam_role_policy_attachment" "beanstalk_service_policy" {
  role       = aws_iam_role.beanstalk_service.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkServiceRolePolicy"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "go_app" {
  name        = "go-app"
  description = "Elastic Beanstalk application for running a Go application"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 128
    delete_source_from_s3 = true
  }
}

# Elastic Beanstalk Configuration Template
resource "aws_elastic_beanstalk_configuration_template" "go_app_template" {
  name                = "go-app-template"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "go_app_env" {
  name                = "go-app-env"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"
}