provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"

  tags = {
    Name = "main-vpc"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "main-subnet"
  }
}

# Create an IAM Role for Elastic Beanstalk EC2 instances
resource "aws_iam_role" "eb_ec2_role" {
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

# Attach a policy to the IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRDSFullAccess"
}

# Create an Instance Profile for Elastic Beanstalk
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create an S3 bucket for the application version source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elastic-beanstalk-app-bucket"

  tags = {
    Name = "Elastic Beanstalk App Bucket"
  }
}

# Upload the application version source bundle to S3
resource "aws_s3_object" "app_version_bundle" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app-version.zip"
  source = "path/to/your/application.zip"

  tags = {
    Name = "App Version Bundle"
  }
}

# Create an Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-elastic-beanstalk-app"
  description = "Elastic Beanstalk Application for demonstration"
}

# Create an Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_version_bundle.id
}

# Create an Elastic Beanstalk Configuration Template
resource "aws_elastic_beanstalk_configuration_template" "config_template" {
  name                = "default-config-template"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

# Create an RDS instance
resource "aws_db_instance" "default" {
  identifier              = "default-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "defaultdb"
  username                = "admin"
  password                = "password123"
  skip_final_snapshot     = true
  publicly_accessible     = false
  vpc_security_group_ids  = [aws_vpc.main.default_security_group_id]
  db_subnet_group_name    = aws_subnet.main.id

  tags = {
    Name = "Default DB Instance"
  }
}

# Create an Elastic Beanstalk Environment
resource "aws_elastic_beanstalk_environment" "env" {
  name                = "my-elastic-beanstalk-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name
  template_name       = aws_elastic_beanstalk_configuration_template.config_template.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_HOSTNAME"
    value     = aws_db_instance.default.endpoint
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_PORT"
    value     = "3306"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_USERNAME"
    value     = "admin"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "RDS_PASSWORD"
    value     = "password123"
  }

  tags = {
    Name = "Elastic Beanstalk Environment"
  }
}