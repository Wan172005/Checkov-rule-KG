provider "aws" {
  region = "us-east-1"
}

# S3 Bucket for Application Versions
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elasticbeanstalk-app-bucket"
}

# S3 Objects for Application Versions
resource "aws_s3_object" "blue_version" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "blue-app.zip"
  source = "path/to/blue-app.zip"
}

resource "aws_s3_object" "green_version" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "green-app.zip"
  source = "path/to/green-app.zip"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "blue-green-app"
  description = "Elastic Beanstalk application for Blue/Green deployment"
}

# Elastic Beanstalk Application Versions
resource "aws_elastic_beanstalk_application_version" "blue_version" {
  name        = "blue-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.blue_version.id
  description = "Blue environment application version"
}

resource "aws_elastic_beanstalk_application_version" "green_version" {
  name        = "green-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.green_version.id
  description = "Green environment application version"
}

# IAM Role for Elastic Beanstalk Environments
resource "aws_iam_role" "beanstalk_role" {
  name = "beanstalk-role"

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

resource "aws_iam_role_policy_attachment" "beanstalk_policy" {
  role       = aws_iam_role.beanstalk_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkEnhancedHealth"
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "blue_env" {
  name                = "blue"
  application         = aws_elastic_beanstalk_application.app.name
  version_label       = aws_elastic_beanstalk_application_version.blue_version.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

resource "aws_elastic_beanstalk_environment" "green_env" {
  name                = "green"
  application         = aws_elastic_beanstalk_application.app.name
  version_label       = aws_elastic_beanstalk_application_version.green_version.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

# Route53 Hosted Zone
resource "aws_route53_zone" "hosted_zone" {
  name = "example.com"
}

# Route53 Weighted Records
resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.hosted_zone.id
  name    = "blue.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.blue_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.blue_env.endpoint_zone_id
    evaluate_target_health = true
  }
  set_identifier = "blue"
  weight         = 50
}

resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.hosted_zone.id
  name    = "green.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.green_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.green_env.endpoint_zone_id
    evaluate_target_health = true
  }
  set_identifier = "green"
  weight         = 50
}