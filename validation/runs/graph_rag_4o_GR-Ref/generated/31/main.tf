provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application source bundle
resource "aws_s3_bucket" "application_bucket" {
  bucket = "elastic-beanstalk-app-bucket"
  tags = {
    Name        = "ElasticBeanstalkAppBucket"
    Environment = "Production"
  }
}

# Upload the application source bundle to the S3 bucket
resource "aws_s3_object" "application_source" {
  bucket                 = aws_s3_bucket.application_bucket.id
  key                    = "app-source-bundle.zip"
  source                 = "path/to/app-source-bundle.zip" # Replace with the actual path to your source bundle
  server_side_encryption = "AES256"
}

# Create an IAM role for Elastic Beanstalk to manage application version lifecycle
data "aws_iam_policy_document" "beanstalk_service_role_policy" {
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
  assume_role_policy = data.aws_iam_policy_document.beanstalk_service_role_policy.json
  tags = {
    Name        = "BeanstalkServiceRole"
    Environment = "Production"
  }
}

# Create the Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "application" {
  name        = "my-elastic-beanstalk-app"
  description = "Elastic Beanstalk application for production environment"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 10
    delete_source_from_s3 = true
  }

  tags = {
    Name        = "ElasticBeanstalkApplication"
    Environment = "Production"
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "application_version" {
  name        = "v1.0.0"
  application = aws_elastic_beanstalk_application.application.name
  description = "Initial version of the application"
  bucket      = aws_s3_bucket.application_bucket.id
  key         = aws_s3_object.application_source.key

  tags = {
    Name        = "ElasticBeanstalkAppVersion"
    Environment = "Production"
  }
}