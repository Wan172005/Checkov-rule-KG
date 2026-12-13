provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application version source bundle
resource "aws_s3_bucket" "sample_bucket" {
  bucket = "sampleapril26426"

  tags = {
    Name        = "ElasticBeanstalkAppBucket"
    Environment = "Production"
  }
}

# Upload the application version source bundle to the S3 bucket
resource "aws_s3_object" "sample_object" {
  bucket = aws_s3_bucket.sample_bucket.id
  key    = "examplebucket_object"
  source = "path/to/your/application.zip" # Replace with the actual path to your application bundle
}

# Create an IAM role for Elastic Beanstalk EC2 instances
data "aws_iam_policy_document" "eb_ec2_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = data.aws_iam_policy_document.eb_ec2_assume_role_policy.json

  tags = {
    Name = "ElasticBeanstalkEC2Role"
  }
}

# Attach the managed policy for Elastic Beanstalk to the IAM role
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

  tags = {
    Environment = "Production"
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "myapp_version" {
  name        = "version"
  application = aws_elastic_beanstalk_application.myapp.name
  bucket      = aws_s3_bucket.sample_bucket.id
  key         = aws_s3_object.sample_object.key
  description = "Application version for myapp"
}

# Create an Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "myapp_env" {
  name                = "myapp-env"
  application         = aws_elastic_beanstalk_application.myapp.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }

  tags = {
    Environment = "Production"
  }
}