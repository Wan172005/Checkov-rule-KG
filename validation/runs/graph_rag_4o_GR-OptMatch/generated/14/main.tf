provider "aws" {
  region = "us-east-1"
}

# Create an S3 bucket for the application source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elasticbeanstalk-app-bucket"
}

resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app-source.zip"
  source = "path/to/your/app-source.zip"
}

# Create an Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-elasticbeanstalk-app"
  description = "Elastic Beanstalk application linked to a database"
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.id
  description = "Version 1 of the application"
}

# Create an IAM role and instance profile for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create a relational database instance
resource "aws_db_instance" "default" {
  identifier              = "default-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
  publicly_accessible     = false
}

# Create an Elastic Beanstalk configuration template
resource "aws_elastic_beanstalk_configuration_template" "config_template" {
  name                = "default-config-template"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

# Create an Elastic Beanstalk environment
resource "aws_elastic_beanstalk_environment" "env" {
  name                = "my-elasticbeanstalk-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  # Pass database connection details as environment variables
  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.default.endpoint
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_USERNAME"
    value     = aws_db_instance.default.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = aws_db_instance.default.password
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}