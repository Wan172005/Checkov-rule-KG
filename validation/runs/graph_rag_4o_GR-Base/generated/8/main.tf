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
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

# Attach a policy to the IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

# Create IAM Instance Profile
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create S3 bucket for application version
resource "aws_s3_bucket" "app_version_bucket" {
  bucket = "my-application-version-bucket"
}

# Upload application version to S3
resource "aws_s3_object" "app_version_object" {
  bucket = aws_s3_bucket.app_version_bucket.id
  key    = "my_application_v1.zip"
  source = "path/to/my_application_v1.zip" # Replace with the actual path to your application zip file
}

# Create Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_application" {
  name        = "my_application"
  description = "Elastic Beanstalk application for my project"
}

# Create Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.my_application.name
  bucket      = aws_s3_bucket.app_version_bucket.id
  key         = aws_s3_object.app_version_object.key
  description = "Version 1 of my application"
}

# Create Elastic Beanstalk Environment 1
resource "aws_elastic_beanstalk_environment" "env1" {
  name                = "my-application-env1"
  application         = aws_elastic_beanstalk_application.my_application.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}

# Create Elastic Beanstalk Environment 2
resource "aws_elastic_beanstalk_environment" "env2" {
  name                = "my-application-env2"
  application         = aws_elastic_beanstalk_application.my_application.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}