provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application source bundle
resource "aws_s3_bucket" "beanstalk_bucket" {
  bucket = "elastic-beanstalk-go-app-bucket"

  tags = {
    Name        = "ElasticBeanstalkBucket"
    Environment = "Production"
  }
}

# Upload the application source bundle to the S3 bucket
resource "aws_s3_object" "beanstalk_source_bundle" {
  bucket = aws_s3_bucket.beanstalk_bucket.id
  key    = "go-app-v1.zip"
  source = "path/to/go-app-v1.zip" # Replace with the actual path to your source bundle

  tags = {
    Name = "GoAppSourceBundle"
  }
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
  name               = "beanstalk_service_role"
  assume_role_policy = data.aws_iam_policy_document.beanstalk_assume_role_policy.json

  tags = {
    Name = "BeanstalkServiceRole"
  }
}

# Create the Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "go_app" {
  name        = "go-app"
  description = "Elastic Beanstalk application running Go"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 128
    delete_source_from_s3 = true
  }

  tags = {
    Name = "GoApp"
  }
}

# Create the Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "go_app_version" {
  name        = "go-app-v1"
  application = aws_elastic_beanstalk_application.go_app.name
  description = "Version 1 of the Go application"
  bucket      = aws_s3_bucket.beanstalk_bucket.id
  key         = aws_s3_object.beanstalk_source_bundle.id

  tags = {
    Name = "GoAppVersion"
  }
}

# Create the Elastic Beanstalk configuration template
resource "aws_elastic_beanstalk_configuration_template" "go_app_template" {
  name                = "go-app-template"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Go 1.x"

  tags = {
    Name = "GoAppTemplate"
  }
}

# Create the Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "go_app_environment" {
  name                = "go-app-env"
  application         = aws_elastic_beanstalk_application.go_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Go 1.x"
  version_label       = aws_elastic_beanstalk_application_version.go_app_version.name

  tags = {
    Name = "GoAppEnvironment"
  }
}