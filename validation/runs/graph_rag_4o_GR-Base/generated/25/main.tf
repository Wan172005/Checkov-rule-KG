provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
}

provider "aws" {
  alias  = "route53"
  region = "us-east-1" # Route 53 is a global service, but we use us-east-1 for management.
}

# IAM Role for Elastic Beanstalk EC2 Instances
resource "aws_iam_role" "eb_ec2_profile3" {
  name               = "eb_ec2_profile3"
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

resource "aws_iam_instance_profile" "eb_ec2_profile3" {
  name = "eb_ec2_profile3"
  role = aws_iam_role.eb_ec2_profile3.name
}

# S3 Buckets for Application Versions
resource "aws_s3_bucket" "app_bucket_us_east" {
  provider = aws.us_east_1
  bucket   = "myapp-us-east-bucket"
}

resource "aws_s3_bucket" "app_bucket_eu_west" {
  provider = aws.eu_west_1
  bucket   = "myapp-eu-west-bucket"
}

# Elastic Beanstalk Applications
resource "aws_elastic_beanstalk_application" "myapp_us_east" {
  provider    = aws.us_east_1
  name        = "myapp_us_east"
  description = "Elastic Beanstalk application in us-east-1"
}

resource "aws_elastic_beanstalk_application" "myapp_eu_west" {
  provider    = aws.eu_west_1
  name        = "myapp_eu_west"
  description = "Elastic Beanstalk application in eu-west-1"
}

# Elastic Beanstalk Application Versions
resource "aws_s3_object" "app_version_us_east" {
  provider = aws.us_east_1
  bucket   = aws_s3_bucket.app_bucket_us_east.id
  key      = "app_version.zip"
  source   = "path/to/app_version.zip"
}

resource "aws_s3_object" "app_version_eu_west" {
  provider = aws.eu_west_1
  bucket   = aws_s3_bucket.app_bucket_eu_west.id
  key      = "app_version.zip"
  source   = "path/to/app_version.zip"
}

resource "aws_elastic_beanstalk_application_version" "app_version_us_east" {
  provider    = aws.us_east_1
  name        = "app_version_us_east"
  application = aws_elastic_beanstalk_application.myapp_us_east.name
  bucket      = aws_s3_bucket.app_bucket_us_east.id
  key         = aws_s3_object.app_version_us_east.key
}

resource "aws_elastic_beanstalk_application_version" "app_version_eu_west" {
  provider    = aws.eu_west_1
  name        = "app_version_eu_west"
  application = aws_elastic_beanstalk_application.myapp_eu_west.name
  bucket      = aws_s3_bucket.app_bucket_eu_west.id
  key         = aws_s3_object.app_version_eu_west.key
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "myenv_us_east" {
  provider            = aws.us_east_1
  name                = "myenv_us_east"
  application         = aws_elastic_beanstalk_application.myapp_us_east.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version_us_east.name
}

resource "aws_elastic_beanstalk_environment" "myenv_eu_west" {
  provider            = aws.eu_west_1
  name                = "myenv_eu_west"
  application         = aws_elastic_beanstalk_application.myapp_eu_west.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version_eu_west.name
}

# RDS Databases
resource "aws_db_instance" "main_db_us_east" {
  provider            = aws.us_east_1
  allocated_storage   = 20
  db_name             = "main_db_us_east"
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

resource "aws_db_instance" "main_db_eu_west" {
  provider            = aws.eu_west_1
  allocated_storage   = 20
  db_name             = "main_db_eu_west"
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  skip_final_snapshot = true
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  provider = aws.route53
  name     = "example.com"
}

# Route 53 Records
resource "aws_route53_record" "us_east_1" {
  provider = aws.route53
  zone_id  = aws_route53_zone.primary.zone_id
  name     = "us-east-1.example.com"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_elastic_beanstalk_environment.myenv_us_east.endpoint_url]
}

resource "aws_route53_record" "eu_west_1" {
  provider = aws.route53
  zone_id  = aws_route53_zone.primary.zone_id
  name     = "eu-west-1.example.com"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_elastic_beanstalk_environment.myenv_eu_west.endpoint_url]
}