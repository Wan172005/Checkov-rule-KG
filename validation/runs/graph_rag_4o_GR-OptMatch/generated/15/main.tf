provider "aws" {
  region = "us-east-1"
}

# IAM Role and Instance Profile for Elastic Beanstalk
resource "aws_iam_role" "eb_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Action    = "sts:AssumeRole",
        Effect    = "Allow",
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_instance_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_role.name
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-app"
  description = "Elastic Beanstalk application for production and staging environments"
}

# S3 Bucket for Application Versions
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elastic-beanstalk-app-bucket"
}

# S3 Objects for Application Versions
resource "aws_s3_object" "prod_app_version" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "prod-app-version.zip"
  source = "path/to/prod-app-version.zip"
}

resource "aws_s3_object" "staging_app_version" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "staging-app-version.zip"
  source = "path/to/staging-app-version.zip"
}

# Elastic Beanstalk Application Versions
resource "aws_elastic_beanstalk_application_version" "prod_version" {
  name        = "prod-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.prod_app_version.id
}

resource "aws_elastic_beanstalk_application_version" "staging_version" {
  name        = "staging-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.staging_app_version.id
}

# RDS Instances
resource "aws_db_instance" "prod_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "prod_db"
  username                = "admin"
  password                = "prod_password"
  publicly_accessible     = false
  skip_final_snapshot     = true
}

resource "aws_db_instance" "staging_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "staging_db"
  username                = "admin"
  password                = "staging_password"
  publicly_accessible     = false
  skip_final_snapshot     = true
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "prod_env" {
  name                = "prod-environment"
  application         = aws_elastic_beanstalk_application.app.name
  version_label       = aws_elastic_beanstalk_application_version.prod_version.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.prod_db.address
  }
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PORT"
    value     = aws_db_instance.prod_db.port
  }
}

resource "aws_elastic_beanstalk_environment" "staging_env" {
  name                = "staging-environment"
  application         = aws_elastic_beanstalk_application.app.name
  version_label       = aws_elastic_beanstalk_application_version.staging_version.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.staging_db.address
  }
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PORT"
    value     = aws_db_instance.staging_db.port
  }
}