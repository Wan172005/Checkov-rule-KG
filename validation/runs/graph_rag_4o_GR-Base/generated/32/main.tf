provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "beanstalk_service" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "beanstalk_service_policy" {
  name   = "beanstalk-service-policy"
  role   = aws_iam_role.beanstalk_service.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })
}

resource "aws_elastic_beanstalk_application" "example" {
  name        = "example-app"
  description = "Elastic Beanstalk application created by Terraform"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_age_in_days       = 5
    delete_source_from_s3 = true
  }
}

resource "aws_s3_bucket" "app_version_bucket" {
  bucket = "example-app-version-bucket"
}

resource "aws_s3_object" "app_version_source" {
  bucket = aws_s3_bucket.app_version_bucket.id
  key    = "source-bundle.zip"
  source = "path/to/source-bundle.zip" # Replace with the actual path to your source bundle
}

resource "aws_elastic_beanstalk_application_version" "example_version" {
  name        = "example-app-v1"
  application = aws_elastic_beanstalk_application.example.name
  description = "Initial application version"
  bucket      = aws_s3_bucket.app_version_bucket.id
  key         = aws_s3_object.app_version_source.key
}