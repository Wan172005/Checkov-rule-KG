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

# Create Subnets
resource "aws_subnet" "public_subnet" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "public-subnet"
  }
}

resource "aws_subnet" "private_subnet" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "private-subnet"
  }
}

# Create an IAM Role for Elastic Beanstalk EC2 instances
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

# Attach a policy to the IAM Role
resource "aws_iam_role_policy_attachment" "eb_ec2_policy" {
  role       = aws_iam_role.eb_ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2FullAccess"
}

# Create an IAM Instance Profile
resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

# Create an S3 Bucket for the application version
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elastic-beanstalk-app-bucket"

  tags = {
    Name = "elastic-beanstalk-app-bucket"
  }
}

# Create an S3 Object for the application version
resource "aws_s3_object" "app_version" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app-version.zip"
  source = "path/to/your/application.zip"
}

# Create an Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-app"
  description = "Elastic Beanstalk Application for production and staging environments"
}

# Create an Elastic Beanstalk Application Version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_version.id
}

# Create RDS Instances
resource "aws_db_instance" "prod_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "prod_db"
  username                = "admin"
  password                = "securepassword"
  publicly_accessible     = true
  vpc_security_group_ids  = []
  db_subnet_group_name    = aws_subnet.private_subnet.id
}

resource "aws_db_instance" "staging_db" {
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "staging_db"
  username                = "admin"
  password                = "securepassword"
  publicly_accessible     = true
  vpc_security_group_ids  = []
  db_subnet_group_name    = aws_subnet.private_subnet.id
}

# Create Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "prod_env" {
  name                = "prod-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DATABASE_URL"
    value     = aws_db_instance.prod_db.endpoint
  }
}

resource "aws_elastic_beanstalk_environment" "staging_env" {
  name                = "staging-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DATABASE_URL"
    value     = aws_db_instance.staging_db.endpoint
  }
}