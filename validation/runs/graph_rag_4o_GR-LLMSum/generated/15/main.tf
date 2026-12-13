provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for application version source bundle
resource "aws_s3_bucket" "app_version_bucket" {
  bucket = "elasticbeanstalk-app-version-bucket"
}

resource "aws_s3_object" "app_version_source" {
  bucket = aws_s3_bucket.app_version_bucket.id
  key    = "app-version.zip"
  source = "path/to/app-version.zip"
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-elasticbeanstalk-app"
  description = "Elastic Beanstalk application for production and staging environments"
}

# Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1.0"
  application = aws_elastic_beanstalk_application.my_app.name
  bucket      = aws_s3_bucket.app_version_bucket.id
  key         = aws_s3_object.app_version_source.id
  description = "Version 1.0 of the application"
}

# IAM Role for Elastic Beanstalk EC2 Instances
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# RDS Instance for Production
resource "aws_db_instance" "prod_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "prod_db"
  username                = "admin"
  password                = "prod_db_password"
  publicly_accessible     = false
  skip_final_snapshot     = true
}

# RDS Instance for Staging
resource "aws_db_instance" "staging_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "staging_db"
  username                = "admin"
  password                = "staging_db_password"
  publicly_accessible     = false
  skip_final_snapshot     = true
}

# Elastic Beanstalk Environment for Production
resource "aws_elastic_beanstalk_environment" "production_env" {
  name                = "production-environment"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.prod_db.address
  }
}

# Elastic Beanstalk Environment for Staging
resource "aws_elastic_beanstalk_environment" "staging_env" {
  name                = "staging-environment"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.staging_db.address
  }
}