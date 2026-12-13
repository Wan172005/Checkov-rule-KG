provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "elastic_beanstalk_role" {
  name               = "elastic_beanstalk_role"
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

resource "aws_iam_role_policy" "elastic_beanstalk_policy" {
  name   = "elastic_beanstalk_policy"
  role   = aws_iam_role.elastic_beanstalk_role.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "elasticbeanstalk:*",
          "ec2:*",
          "s3:*",
          "cloudwatch:*",
          "iam:PassRole",
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-unique-app"
  description = "My Elastic Beanstalk Application"
}

resource "aws_elastic_beanstalk_application_version" "my_app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.my_app.name
  source_bundle {
    S3_bucket = "my-bucket" # Replace with your S3 bucket name
    S3_key    = "my-app.zip" # Replace with your application package key
  }
}

resource "aws_elastic_beanstalk_application_version_lifecycle" "my_app_lifecycle" {
  application = aws_elastic_beanstalk_application.my_app.name

  lifecycle {
    delete_source_from_s3 = true

    version_lifecycle {
      max_age {
        unit  = "Days"
        value = 5
      }
    }
  }
}