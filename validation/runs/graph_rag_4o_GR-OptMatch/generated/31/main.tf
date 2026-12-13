provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket to store the application version source bundle
resource "aws_s3_bucket" "beanstalk_bucket" {
  bucket = "elastic-beanstalk-app-bucket"
}

# Upload the application version source bundle to the S3 bucket
resource "aws_s3_object" "beanstalk_source_bundle" {
  bucket = aws_s3_bucket.beanstalk_bucket.id
  key    = "app-version-source.zip"
  source = "path/to/your/source.zip" # Replace with the path to your source bundle
}

# Create an IAM role for Elastic Beanstalk
resource "aws_iam_role" "beanstalk_service_role" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Attach a policy to the IAM role for Elastic Beanstalk
resource "aws_iam_policy" "beanstalk_service_policy" {
  name        = "beanstalk-service-policy"
  description = "Policy for Elastic Beanstalk service role"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect   = "Allow",
        Action   = [
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket",
          "elasticbeanstalk:DeleteApplicationVersion"
        ],
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the IAM role
resource "aws_iam_role_policy_attachment" "beanstalk_policy_attachment" {
  role       = aws_iam_role.beanstalk_service_role.name
  policy_arn = aws_iam_policy.beanstalk_service_policy.arn
}

# Create the Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "beanstalk_app" {
  name        = "my-elastic-beanstalk-app"
  description = "Elastic Beanstalk application created by Terraform"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service_role.arn
    max_count             = 50
    delete_source_from_s3 = true
  }
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "beanstalk_app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.beanstalk_app.name
  description = "Initial application version"
  bucket      = aws_s3_bucket.beanstalk_bucket.id
  key         = aws_s3_object.beanstalk_source_bundle.id
}