provider "aws" {
  region = "us-east-1"
}

# Create IAM Role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

# Attach AWSElasticBeanstalkWebTier policy to the IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_policy_attachment" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

# Create IAM Instance Profile
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create S3 Bucket for Application Version Source Bundle
resource "aws_s3_bucket" "app_version_bucket" {
  bucket = "my-application-version-bucket"
}

# Upload Application Version Source Bundle to S3
resource "aws_s3_object" "app_version_source" {
  bucket = aws_s3_bucket.app_version_bucket.id
  key    = "my_application_v1.zip"
  source = "path/to/my_application_v1.zip" # Replace with the actual path to your source bundle
}

# Create Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_application" {
  name        = "my_application"
  description = "Elastic Beanstalk application for my_application"
}

# Create Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "my_application_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.my_application.name
  bucket      = aws_s3_bucket.app_version_bucket.id
  key         = aws_s3_object.app_version_source.id
  description = "Version 1 of my_application"
}

# Create Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "my_environment" {
  name                = "my-environment"
  application         = aws_elastic_beanstalk_application.my_application.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8" # Replace with your desired solution stack
  tier                = "WebServer"
  version_label       = aws_elastic_beanstalk_application_version.my_application_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}