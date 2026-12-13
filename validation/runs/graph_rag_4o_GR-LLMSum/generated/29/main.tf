provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elastic-beanstalk-go-app-bucket"
}

# Upload the application source bundle to the S3 bucket
resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "go-app-v1.zip"
  source = "path/to/your/go-app-v1.zip" # Replace with the path to your application source bundle
}

# Create an IAM role for Elastic Beanstalk application version lifecycle
resource "aws_iam_role" "beanstalk_service_role" {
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

# Attach a policy to the IAM role
resource "aws_iam_role_policy" "beanstalk_service_policy" {
  name   = "beanstalk-service-policy"
  role   = aws_iam_role.beanstalk_service_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:DeleteObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.app_bucket.arn,
          "${aws_s3_bucket.app_bucket.arn}/*"
        ]
      }
    ]
  })
}

# Create the Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "go_app" {
  name        = "go-app"
  description = "Elastic Beanstalk application for a Go application"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 10
    delete_source_from_s3 = true
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "go_app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.go_app.name
  description = "Version 1 of the Go application"
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.id
}

# Create an Elastic Beanstalk configuration template
resource "aws_elastic_beanstalk_configuration_template" "go_app_template" {
  name                = "go-app-template"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Go 1.x"
}

# Create an Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "go_app_env" {
  name                = "go-app-env"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Go 1.x"
  version_label       = aws_elastic_beanstalk_application_version.go_app_version.name
}