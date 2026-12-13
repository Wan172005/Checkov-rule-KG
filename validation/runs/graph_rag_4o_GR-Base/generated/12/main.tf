provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for application version source bundles
resource "aws_s3_bucket" "app_bucket" {
  bucket = "blue-green-deployment-bucket"
}

# Upload application version source bundle to S3
resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "application-v1.zip"
  source = "application-v1.zip"
}

# Create Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "blue-green-app"
  description = "Elastic Beanstalk application for Blue/Green deployment"
}

# Create Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.id
}

# Create Elastic Beanstalk Configuration Template
resource "aws_elastic_beanstalk_configuration_template" "config_template" {
  name                = "blue-green-config-template"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

# Create Elastic Beanstalk Environment for "blue"
resource "aws_elastic_beanstalk_environment" "blue_env" {
  name                = "blue-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name
}

# Create Elastic Beanstalk Environment for "green"
resource "aws_elastic_beanstalk_environment" "green_env" {
  name                = "green-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name
}

# Create Route53 Hosted Zone
resource "aws_route53_zone" "hosted_zone" {
  name = "bluegreen.example.com"
}

# Create Route53 Record for "blue" environment with weighted routing
resource "aws_route53_record" "blue_record" {
  zone_id = aws_route53_zone.hosted_zone.id
  name    = "blue.bluegreen.example.com"
  type    = "CNAME"
  ttl     = 60
  records = [aws_elastic_beanstalk_environment.blue_env.endpoint_url]

  weighted_routing_policy {
    weight = 50
  }
}

# Create Route53 Record for "green" environment with weighted routing
resource "aws_route53_record" "green_record" {
  zone_id = aws_route53_zone.hosted_zone.id
  name    = "green.bluegreen.example.com"
  type    = "CNAME"
  ttl     = 60
  records = [aws_elastic_beanstalk_environment.green_env.endpoint_url]

  weighted_routing_policy {
    weight = 50
  }
}