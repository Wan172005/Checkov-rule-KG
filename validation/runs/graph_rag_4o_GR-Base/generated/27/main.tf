provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application version source bundle
resource "aws_s3_bucket" "application_bucket" {
  bucket = "my-application-bucket"
}

# Upload the application version source bundle to the S3 bucket
resource "aws_s3_object" "application_source" {
  bucket = aws_s3_bucket.application_bucket.id
  key    = "application-source.zip"
  source = "path/to/application-source.zip" # Replace with the actual path to your source bundle
}

# Create an Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "my_application" {
  name        = "my_application"
  description = "Elastic Beanstalk application created by Terraform"
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "my_application_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.my_application.name
  bucket      = aws_s3_bucket.application_bucket.id
  key         = aws_s3_object.application_source.id
  description = "Version 1 of my application"
}

# Create an IAM role for Elastic Beanstalk EC2 instances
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

# Attach the necessary policies to the IAM role
resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy_additional" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkMulticontainerDocker"
}

# Create an instance profile for the IAM role
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create an Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "web_server_environment" {
  name                = "my-web-server-environment"
  application         = aws_elastic_beanstalk_application.my_application.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.my_application_version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}