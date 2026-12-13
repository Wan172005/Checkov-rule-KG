provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application version source bundle
resource "aws_s3_bucket" "beanstalk_bucket" {
  bucket = "elastic-beanstalk-app-bucket"

  tags = {
    Name        = "ElasticBeanstalkBucket"
    Environment = "Production"
  }
}

# Upload the application version source bundle to the S3 bucket
resource "aws_s3_object" "beanstalk_source_bundle" {
  bucket = aws_s3_bucket.beanstalk_bucket.id
  key    = "app-source-bundle.zip"
  source = "path/to/app-source-bundle.zip" # Replace with the actual path to your source bundle
}

# Create an IAM role for Elastic Beanstalk
data "aws_iam_policy_document" "beanstalk_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["elasticbeanstalk.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "beanstalk_service_role" {
  name               = "beanstalk-service-role"
  assume_role_policy = data.aws_iam_policy_document.beanstalk_assume_role_policy.json

  tags = {
    Name = "BeanstalkServiceRole"
  }
}

# Create the Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "beanstalk_app" {
  name        = "my-elastic-beanstalk-app"
  description = "Elastic Beanstalk application created by Terraform"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_age_in_days       = 5
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Production"
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "beanstalk_app_version" {
  name        = "v1.0.0"
  application = aws_elastic_beanstalk_application.beanstalk_app.name
  description = "Initial application version"
  bucket      = aws_s3_bucket.beanstalk_bucket.id
  key         = aws_s3_object.beanstalk_source_bundle.id

  tags = {
    Version = "v1.0.0"
  }
}