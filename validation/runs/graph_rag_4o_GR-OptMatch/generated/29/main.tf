provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store application source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elastic-beanstalk-go-app-bucket"
  acl    = "private"
}

# S3 Object for the application source bundle
resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "go-app-v1.zip"
  source = "path/to/your/go-app-v1.zip" # Replace with the local path to your application source bundle
}

# IAM Role for Elastic Beanstalk
resource "aws_iam_role" "beanstalk_service_role" {
  name = "elastic-beanstalk-service-role"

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

# IAM Policy Attachment for Elastic Beanstalk Service Role
resource "aws_iam_role_policy_attachment" "beanstalk_service_policy" {
  role       = aws_iam_role.beanstalk_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkEnhancedHealth"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "go_app" {
  name        = "go-app"
  description = "Elastic Beanstalk application for running a Go application"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 128
    delete_source_from_s3 = true
  }
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "go_app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.go_app.name
  description = "Version 1 of the Go application"
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.id
}

# Elastic Beanstalk Configuration Template
resource "aws_elastic_beanstalk_configuration_template" "go_app_template" {
  name                = "go-app-template"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "SingleInstance"
  }
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "go_app_env" {
  name                = "go-app-env"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"
  version_label       = aws_elastic_beanstalk_application_version.go_app_version.name
}