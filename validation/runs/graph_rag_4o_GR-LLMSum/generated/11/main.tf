provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application version source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "unique-app-bucket-name-12345" # Replace with a globally unique name
  acl    = "private"
}

# Upload the application version source bundle to the S3 bucket
resource "aws_s3_object" "app_object" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "examplebucket_object"
  source = "path/to/your/source/bundle.zip" # Replace with the path to your source bundle
}

# Create an IAM role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Attach the managed policy for Elastic Beanstalk EC2 instances to the IAM role
resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWebTier"
}

# Create an instance profile for the IAM role
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create an Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "myapp" {
  name        = "myapp"
  description = "Elastic Beanstalk application for myapp"
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "version" {
  name        = "version"
  application = aws_elastic_beanstalk_application.myapp.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_object.key
  description = "Application version for myapp"
}

# Create an Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "eb_env" {
  name                = "eb-env"
  application         = aws_elastic_beanstalk_application.myapp.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.2 running Python 3.8" # Replace with your desired platform
  version_label       = aws_elastic_beanstalk_application_version.version.name

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}

# Create a Route 53 hosted zone
resource "aws_route53_zone" "main" {
  name = "example.com" # Replace with your domain name
}

# Create a Route 53 record to direct traffic to the Elastic Beanstalk environment
resource "aws_route53_record" "eb_env_record" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "www.example.com" # Replace with your subdomain
  type    = "CNAME"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.eb_env.endpoint_url]
}