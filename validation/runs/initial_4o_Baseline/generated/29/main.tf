provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "eb_role" {
  name               = "eb-application-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eb_role_policy" {
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkFullAccess"
  role       = aws_iam_role.eb_role.name
}

resource "aws_iam_instance_profile" "eb_instance_profile" {
  name = "eb-instance-profile"
  role = aws_iam_role.eb_role.name
}

resource "aws_elastic_beanstalk_application" "go_app" {
  name        = "GoApplication"
  description = "Elastic Beanstalk Application running a Go version"
}

resource "aws_elastic_beanstalk_environment" "go_env" {
  name                = "GoEnvironment"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2/3.1.0 running Go 1.16" # Change the version as required

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "InstanceProfile"
    value     = aws_iam_instance_profile.eb_instance_profile.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "GO_ENV"
    value     = "production"
  }
}

resource "aws_s3_bucket" "go_app_bucket" {
  bucket = "go-application-bucket-${random_string.bucket_suffix.result}"
  acl    = "private"
}

resource "random_string" "bucket_suffix" {
  length  = 8
  special = false
}

resource "aws_s3_bucket_object" "go_app_zip" {
  bucket = aws_s3_bucket.go_app_bucket.bucket
  key    = "go_app.zip"
  source = "path_to_your_go_application.zip"
}