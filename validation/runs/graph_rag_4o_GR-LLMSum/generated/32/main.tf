# Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# IAM Role for Elastic Beanstalk Application Version Lifecycle
resource "aws_iam_role" "beanstalk_service" {
  name               = "beanstalk-service-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticbeanstalk.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

# IAM Policy for Elastic Beanstalk Application Version Lifecycle
resource "aws_iam_policy" "beanstalk_service_policy" {
  name        = "beanstalk-service-policy"
  description = "Policy for Elastic Beanstalk to manage application versions"
  policy      = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Action": [
        "s3:DeleteObject",
        "s3:GetObject",
        "s3:ListBucket",
        "elasticbeanstalk:DeleteApplicationVersion",
        "elasticbeanstalk:DescribeApplicationVersions"
      ],
      "Resource": "*"
    }
  ]
}
EOF
}

# Attach IAM Policy to IAM Role
resource "aws_iam_role_policy_attachment" "beanstalk_service_attachment" {
  role       = aws_iam_role.beanstalk_service.name
  policy_arn = aws_iam_policy.beanstalk_service_policy.arn
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "example" {
  name        = "example-beanstalk-app"
  description = "Elastic Beanstalk application with version lifecycle"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_age_in_days       = 5
    delete_source_from_s3 = true
  }
}