provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for storing the application version
resource "aws_s3_bucket" "app_bucket" {
  bucket = "sampleapril26426"

  tags = {
    Name        = "ElasticBeanstalkAppBucket"
    Environment = "Production"
  }
}

# Create an SQS queue for batch job processing
resource "aws_sqs_queue" "batch_job_queue" {
  name = "batch_job_queue"

  tags = {
    Name        = "BatchJobQueue"
    Environment = "Production"
  }
}

# Create an IAM role for Elastic Beanstalk EC2 instances
data "aws_iam_policy_document" "eb_ec2_assume_role_policy" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = data.aws_iam_policy_document.eb_ec2_assume_role_policy.json

  tags = {
    Name        = "ElasticBeanstalkEC2Role"
    Environment = "Production"
  }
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
  description = "Elastic Beanstalk application for batch job processing"

  tags = {
    Name        = "BatchJobApp"
    Environment = "Production"
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  application = aws_elastic_beanstalk_application.batch_job_app.name
  name        = "version"
  bucket      = aws_s3_bucket.app_bucket.bucket
  key         = "examplebucket_object"

  tags = {
    Name        = "BatchJobAppVersion"
    Environment = "Production"
  }
}

# Create an Elastic Beanstalk worker environment
resource "aws_elastic_beanstalk_environment" "worker_env" {
  name                = "batch-job-worker-env"
  application         = aws_elastic_beanstalk_application.batch_job_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.9 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  tier {
    name    = "Worker"
    type    = "SQS/HTTP"
    version = "1.0"
  }

  setting {
    namespace = "aws:elasticbeanstalk:sqsd"
    name      = "WorkerQueueURL"
    value     = aws_sqs_queue.batch_job_queue.id
  }

  tags = {
    Name        = "BatchJobWorkerEnvironment"
    Environment = "Production"
  }
}