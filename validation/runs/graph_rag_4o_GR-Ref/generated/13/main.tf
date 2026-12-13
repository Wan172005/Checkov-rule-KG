provider "aws" {
  alias  = "us_west"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu_central"
  region = "eu-central-1"
}

provider "aws" {
  region = "us-west-2" # Default provider for Route53 resources
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  name        = "multi-region-app"
  description = "Elastic Beanstalk application for multi-region deployment"
}

# S3 Bucket for US West
resource "aws_s3_bucket" "us_west_bucket" {
  provider = aws.us_west
  bucket   = "us-west-app-bucket"
  tags = {
    Name        = "US West Bucket"
    Environment = "Production"
  }
}

# S3 Object for US West
resource "aws_s3_object" "us_west_object" {
  provider = aws.us_west
  bucket   = aws_s3_bucket.us_west_bucket.id
  key      = "app-v1.zip"
  source   = "path/to/app-v1.zip"
}

# Elastic Beanstalk Application Version for US West
resource "aws_elastic_beanstalk_application_version" "us_west_version" {
  provider    = aws.us_west
  name        = "us-west-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.us_west_bucket.id
  key         = aws_s3_object.us_west_object.id
}

# Elastic Beanstalk Environment for US West
resource "aws_elastic_beanstalk_environment" "us_west_env" {
  provider            = aws.us_west
  name                = "us_west"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.us_west_version.name
}

# S3 Bucket for EU Central
resource "aws_s3_bucket" "eu_central_bucket" {
  provider = aws.eu_central
  bucket   = "eu-central-app-bucket"
  tags = {
    Name        = "EU Central Bucket"
    Environment = "Production"
  }
}

# S3 Object for EU Central
resource "aws_s3_object" "eu_central_object" {
  provider = aws.eu_central
  bucket   = aws_s3_bucket.eu_central_bucket.id
  key      = "app-v1.zip"
  source   = "path/to/app-v1.zip"
}

# Elastic Beanstalk Application Version for EU Central
resource "aws_elastic_beanstalk_application_version" "eu_central_version" {
  provider    = aws.eu_central
  name        = "eu-central-version"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.eu_central_bucket.id
  key         = aws_s3_object.eu_central_object.id
}

# Elastic Beanstalk Environment for EU Central
resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  provider            = aws.eu_central
  name                = "eu_central"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.eu_central_version.name
}

# Route53 Hosted Zone
resource "aws_route53_zone" "main_zone" {
  name = "example.com"
}

# Route53 Record for US West
resource "aws_route53_record" "us_west_record" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name    = "app.example.com"
  type    = "A"
  ttl     = 300
  geolocation_routing_policy {
    country = "US"
  }
  set_identifier = "us-west"
  records        = [aws_elastic_beanstalk_environment.us_west_env.cname]
}

# Route53 Record for EU Central
resource "aws_route53_record" "eu_central_record" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name    = "app.example.com"
  type    = "A"
  ttl     = 300
  geolocation_routing_policy {
    country = "DE"
  }
  set_identifier = "eu-central"
  records        = [aws_elastic_beanstalk_environment.eu_central_env.cname]
}