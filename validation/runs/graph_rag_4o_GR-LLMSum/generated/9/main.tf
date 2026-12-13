provider "aws" {
  region = "us-east-1"
}

# S3 Bucket and Object
resource "aws_s3_bucket" "batch_job_bucket" {
  bucket = "sampleapril26426"
}

resource "aws_s3_bucket_object" "batch_job_object" {
  bucket = aws_s3_bucket.batch_job_bucket.id
  key    = "examplebucket_object"
  source = "path/to/your/source/file.zip" # Replace with the actual path to your application source code
}

# SQS Queue
resource "aws_sqs_queue" "batch_job_queue" {
  name = "batch_job_queue"
}

# IAM Role for Elastic Beanstalk EC2 Instances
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

# IAM Policy for Elastic Beanstalk EC2 Role
resource "aws_iam_policy" "eb_ec2_policy" {
  name        = "eb_ec2_policy"
  description = "Policy for Elastic Beanstalk EC2 instances to access S3 and SQS"
  policy      = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action   = ["s3:GetObject", "s3:ListBucket"]
        Effect   = "Allow"
        Resource = [
          aws_s3_bucket.batch_job_bucket.arn,
          "${aws_s3_bucket.batch_job_bucket.arn}/*"
        ]
      },
      {
        Action   = ["sqs:SendMessage", "sqs:ReceiveMessage", "sqs:DeleteMessage", "sqs:GetQueueAttributes"]
        Effect   = "Allow"
        Resource = aws_sqs_queue.batch_job_queue.arn
      }
    ]
  })
}

# Attach Policy to IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_policy_attachment" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = aws_iam_policy.eb_ec2_policy.arn
}

# IAM Instance Profile
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "batch_job_app" {
  name        = "batch_job_app"
  description = "Elastic Beanstalk application for batch processing jobs"
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "batch_job_version" {
  name        = "version"
  application = aws_elastic_beanstalk_application.batch_job_app.name
  bucket      = aws_s3_bucket.batch_job_bucket.id
  key         = aws_s3_bucket_object.batch_job_object.key
}

# Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "batch_job_env" {
  name                = "batch_job_env"
  application         = aws_elastic_beanstalk_application.batch_job_app.name
  version_label       = aws_elastic_beanstalk_application_version.batch_job_version.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8" # Replace with the appropriate stack for your application

  tier {
    name    = "Worker"
    type    = "SQS/HTTP"
    version = "1.0"
  }

  setting {
    namespace = "aws:elasticbeanstalk:sqsd"
    name      = "WorkerQueueURL"
    value     = aws_sqs_queue.batch_job_queue.url
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}