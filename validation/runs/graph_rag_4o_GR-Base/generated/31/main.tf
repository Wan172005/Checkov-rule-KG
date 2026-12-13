provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk Application Version Lifecycle
resource "aws_iam_role" "beanstalk_service" {
  name = "beanstalk-service-role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticbeanstalk.amazonaws.com"
      }
    }
  ]
}
EOF
}

# IAM Policy Attachment for Elastic Beanstalk Service Role
resource "aws_iam_role_policy_attachment" "beanstalk_service_policy" {
  role       = aws_iam_role.beanstalk_service.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
}

# S3 Bucket for Application Source Bundle
resource "aws_s3_bucket" "application_bucket" {
  bucket = "elasticbeanstalk-app-source-bucket"
}

# S3 Object for Application Source Bundle
resource "aws_s3_object" "application_source" {
  bucket = aws_s3_bucket.application_bucket.id
  key    = "app-source-bundle.zip"
  source = "app-source-bundle.zip" # Ensure this file exists locally or in the specified path
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "application" {
  name        = "my-elasticbeanstalk-app"
  description = "Elastic Beanstalk application created by Terraform"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 128
    delete_source_from_s3 = true
  }
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "application_version" {
  name        = "v1.0"
  application = aws_elastic_beanstalk_application.application.name
  description = "Initial application version"
  bucket      = aws_s3_bucket.application_bucket.id
  key         = aws_s3_object.application_source.id
}