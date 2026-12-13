provider "aws" {
  region = "us-east-1"
}

# S3 Bucket to store the application version source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "my-application-bucket"
}

# S3 Object for the application version source bundle
resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app-source-bundle.zip"
  source = "path/to/your/app-source-bundle.zip" # Replace with the actual path to your source bundle
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_application" {
  name        = "my_application"
  description = "Elastic Beanstalk application for my web server"
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.my_application.name
  description = "Initial version of the application"
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.id
}

# IAM Role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# IAM Policy for the Elastic Beanstalk EC2 Role
resource "aws_iam_policy" "eb_ec2_policy" {
  name        = "eb_ec2_policy"
  description = "Policy for Elastic Beanstalk EC2 instances"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = [
          "s3:*",
          "ec2:*",
          "elasticbeanstalk:*",
          "cloudwatch:*",
          "autoscaling:*"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_policy_attachment" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = aws_iam_policy.eb_ec2_policy.arn
}

# Instance Profile for Elastic Beanstalk EC2 instances
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "web_server_env" {
  name                = "my-web-server-env"
  application         = aws_elastic_beanstalk_application.my_application.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8" # Replace with your desired platform
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced" # Change to "SingleInstance" if you don't want a load balancer
  }
}