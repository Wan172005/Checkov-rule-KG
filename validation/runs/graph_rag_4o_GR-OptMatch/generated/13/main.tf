provider "aws" {
  alias  = "us_west"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu_central"
  region = "eu-central-1"
}

provider "aws" {
  region = "us-east-1" # Default region for Route53
}

# Create an Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-app"
  description = "Elastic Beanstalk application for geolocation-based routing"
}

# S3 Buckets for Application Versions
resource "aws_s3_bucket" "us_west_bucket" {
  provider = aws.us_west
  bucket   = "my-app-us-west-bucket"
}

resource "aws_s3_bucket" "eu_central_bucket" {
  provider = aws.eu_central
  bucket   = "my-app-eu-central-bucket"
}

# S3 Objects for Application Versions
resource "aws_s3_object" "us_west_object" {
  provider = aws.us_west
  bucket   = aws_s3_bucket.us_west_bucket.id
  key      = "app-version-us-west.zip"
  source   = "path/to/app-version-us-west.zip"
}

resource "aws_s3_object" "eu_central_object" {
  provider = aws.eu_central
  bucket   = aws_s3_bucket.eu_central_bucket.id
  key      = "app-version-eu-central.zip"
  source   = "path/to/app-version-eu-central.zip"
}

# Elastic Beanstalk Application Versions
resource "aws_elastic_beanstalk_application_version" "us_west_version" {
  provider    = aws.us_west
  name        = "us-west-version"
  application = aws_elastic_beanstalk_application.my_app.name
  bucket      = aws_s3_bucket.us_west_bucket.id
  key         = aws_s3_object.us_west_object.id
}

resource "aws_elastic_beanstalk_application_version" "eu_central_version" {
  provider    = aws.eu_central
  name        = "eu-central-version"
  application = aws_elastic_beanstalk_application.my_app.name
  bucket      = aws_s3_bucket.eu_central_bucket.id
  key         = aws_s3_object.eu_central_object.id
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "us_west_env" {
  provider            = aws.us_west
  name                = "us_west"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.us_west_version.name
}

resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  provider            = aws.eu_central
  name                = "eu_central"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.eu_central_version.name
}

# Route53 Hosted Zone
resource "aws_route53_zone" "my_zone" {
  name = "example.com"
}

# Route53 Records with Geolocation Routing
resource "aws_route53_record" "us_west_record" {
  zone_id = aws_route53_zone.my_zone.zone_id
  name    = "app.example.com"
  type    = "A"
  ttl     = 300
  set_identifier = "us-west"
  geolocation_routing_policy {
    country = "US"
  }
  records = [aws_elastic_beanstalk_environment.us_west_env.endpoint_url]
}

resource "aws_route53_record" "eu_central_record" {
  zone_id = aws_route53_zone.my_zone.zone_id
  name    = "app.example.com"
  type    = "A"
  ttl     = 300
  set_identifier = "eu-central"
  geolocation_routing_policy {
    country = "DE"
  }
  records = [aws_elastic_beanstalk_environment.eu_central_env.endpoint_url]
}