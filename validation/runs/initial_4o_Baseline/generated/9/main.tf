provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Effect = "Allow"
        Sid = "
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_s3_bucket" "sample_bucket" {
  bucket = "sampleapril26426"
}

resource "aws_s3_bucket_object" "example_object" {
  bucket = aws_s3_bucket.sample_bucket.bucket
  key    = "examplebucket_object"
  source = "path/to/local/file"
}

resource "aws_sqs_queue" "batch_job_queue" {
  name = "batch_job_queue"
}

resource "aws_elastic_beanstalk_application" "batch_job_app" {
  name = "batch_job_app"
}

resource "aws_elastic_beanstalk_environment" "worker_environment" {
  name                = "worker-env"
  application         = aws_elastic_beanstalk_application.batch_job_app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.2 running Python 3.8"
  
  settings = [
    {
      namespace = "aws:elasticbeanstalk:environment"
      option_name = "ServiceRole"
      value = aws_iam_role.eb_ec2_role.arn
    },
    {
      namespace = "aws:elasticbeanstalk:environment"
      option_name = "WorkerQueueURL"
      value = aws_sqs_queue.batch_job_queue.id
    }
  ]
}

resource "aws_elastic_beanstalk_application_version" "version" {
  application = aws_elastic_beanstalk_application.batch_job_app.name
  version_label = "version"
  source_bundle {
    s3_bucket = aws_s3_bucket.sample_bucket.bucket
    s3_key    = aws_s3_bucket_object.example_object.key
  }
}