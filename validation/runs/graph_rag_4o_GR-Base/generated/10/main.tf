provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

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

# Attach necessary policies to the IAM Role
resource "aws_iam_policy_attachment" "eb_ec2_role_policies" {
  name       = "eb_ec2_role_policies"
  roles      = [aws_iam_role.eb_ec2_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

resource "aws_iam_policy_attachment" "eb_ec2_role_additional_policies" {
  name       = "eb_ec2_role_additional_policies"
  roles      = [aws_iam_role.eb_ec2_role.name]
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkMulticontainerDocker"
}

# Instance Profile for Elastic Beanstalk EC2 instances
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# S3 Bucket for application version source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "sampleapril26426"
}

# S3 Object for application version source bundle
resource "aws_s3_object" "app_object" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "examplebucket_object"
  source = "path/to/your/source/bundle.zip" # Replace with the actual path to your source bundle
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "myapp" {
  name        = "myapp"
  description = "Elastic Beanstalk application created by Terraform"
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "version"
  application = aws_elastic_beanstalk_application.myapp.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_object.key
  description = "Application version created by Terraform"
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "myapp_env" {
  name                = "myapp-env"
  application         = aws_elastic_beanstalk_application.myapp.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8" # Replace with your desired platform
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}