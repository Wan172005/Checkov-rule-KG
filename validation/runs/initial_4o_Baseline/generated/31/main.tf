provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "elastic_beanstalk_role" {
  name = "elastic_beanstalk_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
        Effect    = "Allow"
        Sid       = "
      },
    ]
  })
}

resource "aws_iam_policy_attachment" "elastic_beanstalk_policy_attachment" {
  name       = "elastic_beanstalk_policy_attachment"
  roles      = [aws_iam_role.elastic_beanstalk_role.name]
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkFullAccess"
}

resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-application"
  description = "My Elastic Beanstalk application"
}

resource "aws_elastic_beanstalk_application_version" "app_version" {
  name                = "v1"
  application        = aws_elastic_beanstalk_application.app.name
  source_bundle {
    s3_bucket = "my-s3-bucket"
    s3_key    = "my-app.zip"
  }
}

resource "aws_elastic_beanstalk_environment" "env" {
  name                = "my-environment"
  application        = aws_elastic_beanstalk_application.app.name
  solution_stack     = "64bit Amazon Linux 2 v5.4.2 running Python 3.8"
  version_label      = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "ENV_VAR"
    value     = "value"
  }
}

resource "aws_elastic_beanstalk_application_version_lifecycle" "lifecycle_config" {
  application = aws_elastic_beanstalk_application.app.name

  lifecycle {
    service_role = aws_iam_role.elastic_beanstalk_role.arn
    remove_from_termination = false
  }
}