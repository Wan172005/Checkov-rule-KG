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
resource "aws_subnet" "blue" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "blue-subnet"
  }
}

resource "aws_subnet" "green" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.2.0/24"

  tags = {
    Name = "green-subnet"
  }
}

# Create an S3 bucket for the application source bundle
resource "aws_s3_bucket" "app_bucket" {
  bucket = "elasticbeanstalk-app-bucket"

  tags = {
    Name = "ElasticBeanstalkAppBucket"
  }
}

# Upload the application source bundle to S3
resource "aws_s3_object" "app_source" {
  bucket = aws_s3_bucket.app_bucket.id
  key    = "app-source.zip"
  source = "path/to/your/application/source.zip"
}

# Create an Elastic Beanstalk application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "blue-green-app"
  description = "Elastic Beanstalk application for Blue/Green deployment"
}

# Create an Elastic Beanstalk application version
resource "aws_elastic_beanstalk_application_version" "app_version" {
  name        = "v1"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.app_bucket.id
  key         = aws_s3_object.app_source.key
}

# Create IAM roles for Elastic Beanstalk
resource "aws_iam_role" "beanstalk_service_role" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "beanstalk_service_role_policy" {
  role       = aws_iam_role.beanstalk_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkEnhancedHealth"
}

# Create Elastic Beanstalk environments
resource "aws_elastic_beanstalk_environment" "blue" {
  name                = "blue-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.2 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:ec2:vpc"
    name      = "Subnets"
    value     = aws_subnet.blue.id
  }

  tags = {
    Environment = "Blue"
  }
}

resource "aws_elastic_beanstalk_environment" "green" {
  name                = "green-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.2 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.app_version.name

  setting {
    namespace = "aws:ec2:vpc"
    name      = "Subnets"
    value     = aws_subnet.green.id
  }

  tags = {
    Environment = "Green"
  }
}

# Create a Route53 hosted zone
resource "aws_route53_zone" "main" {
  name = "example.com"
}

# Create Route53 records with weighted routing
resource "aws_route53_record" "blue" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "blue.example.com"
  type    = "CNAME"
  ttl     = 60
  records = [aws_elastic_beanstalk_environment.blue.endpoint_url]

  set_identifier = "blue"
  weight         = 50
}

resource "aws_route53_record" "green" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "green.example.com"
  type    = "CNAME"
  ttl     = 60
  records = [aws_elastic_beanstalk_environment.green.endpoint_url]

  set_identifier = "green"
  weight         = 50
}