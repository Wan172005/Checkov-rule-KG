provider "aws" {
  alias  = "us_west"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu_central"
  region = "eu-central-1"
}

provider "aws" {
  alias  = "global"
  region = "us-east-1" # Route53 is a global service, but we use a default region for API calls
}

# Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "app" {
  provider    = aws.global
  name        = "my-beanstalk-app"
  description = "Elastic Beanstalk application for multi-region deployment"
}

# S3 Buckets for Application Versions
resource "aws_s3_bucket" "us_west_bucket" {
  provider = aws.us_west
  bucket   = "us-west-beanstalk-app-bucket"
}

resource "aws_s3_bucket" "eu_central_bucket" {
  provider = aws.eu_central
  bucket   = "eu-central-beanstalk-app-bucket"
}

# S3 Objects for Application Versions
resource "aws_s3_object" "us_west_object" {
  provider = aws.us_west
  bucket   = aws_s3_bucket.us_west_bucket.id
  key      = "app-v1.zip"
  source   = "path/to/app-v1.zip"
}

resource "aws_s3_object" "eu_central_object" {
  provider = aws.eu_central
  bucket   = aws_s3_bucket.eu_central_bucket.id
  key      = "app-v1.zip"
  source   = "path/to/app-v1.zip"
}

# Elastic Beanstalk Application Versions
resource "aws_elastic_beanstalk_application_version" "us_west_version" {
  provider    = aws.us_west
  name        = "v1-us-west"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.us_west_bucket.id
  key         = aws_s3_object.us_west_object.id
}

resource "aws_elastic_beanstalk_application_version" "eu_central_version" {
  provider    = aws.eu_central
  name        = "v1-eu-central"
  application = aws_elastic_beanstalk_application.app.name
  bucket      = aws_s3_bucket.eu_central_bucket.id
  key         = aws_s3_object.eu_central_object.id
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "us_west_env" {
  provider            = aws.us_west
  name                = "us-west-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.us_west_version.name
}

resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  provider            = aws.eu_central
  name                = "eu-central-env"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.eu_central_version.name
}

# Route53 Hosted Zone
resource "aws_route53_zone" "main" {
  provider = aws.global
  name     = "example.com"
}

# Route53 Records for Geolocation Routing
resource "aws_route53_record" "us_west_record" {
  provider = aws.global
  zone_id  = aws_route53_zone.main.zone_id
  name     = "app.example.com"
  type     = "CNAME"
  ttl      = 300
  set_identifier = "us-west"
  geolocation_routing_policy {
    country = "US"
  }
  records = [aws_elastic_beanstalk_environment.us_west_env.endpoint_url]
}

resource "aws_route53_record" "eu_central_record" {
  provider = aws.global
  zone_id  = aws_route53_zone.main.zone_id
  name     = "app.example.com"
  type     = "CNAME"
  ttl      = 300
  set_identifier = "eu-central"
  geolocation_routing_policy {
    country = "DE"
  }
  records = [aws_elastic_beanstalk_environment.eu_central_env.endpoint_url]
}