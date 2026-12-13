provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store application versions
resource "aws_s3_bucket" "app_bucket" {
  bucket = "sampleapril26426"
}

# Create an S3 object in the bucket
resource "aws_s3_object" "app_version_object" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "examplebucket_object"
  content = "Sample application version content"
}

# Create an SQS queue for batch processing
resource "aws_sqs_queue" "batch_job_queue" {
  name = "batch_job_queue"
}

# Create an IAM role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

# Attach policies to the IAM role
resource "aws_iam_role_policy_attachment" "eb_ec2_role_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkWorkerTier"
}

# Create an instance profile for the IAM role
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create an Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "batch_job_app" {
  name        = "batch_job_app"
  description = "Elastic Beanstalk application for batch processing jobs"
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  application = aws_elastic_beanstalk_application.batch_job_app.name
  name        = "version"
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_version_object.key
}

# Create an Elastic Beanstalk worker environment
resource "aws_elastic_beanstalk_environment" "batch_job_env" {
  name                = "batch_job_env"
  application         = aws_elastic_beanstalk_application.batch_job_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  tier {
    name    = "Worker"
    type    = "SQS/HTTP"
    version = "1.0"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "ServiceRole"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:sqsd"
    name      = "WorkerQueueURL"
    value     = aws_sqs_queue.batch_job_queue.id
  }
}