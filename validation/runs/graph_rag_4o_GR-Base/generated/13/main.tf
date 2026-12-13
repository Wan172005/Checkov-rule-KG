provider "aws" {
  alias  = "us_west"
  region = "us-west-2"
}

provider "aws" {
  alias  = "eu_central"
  region = "eu-central-1"
}

# S3 Bucket and Application Version for US West Region
resource "aws_s3_bucket" "us_west_bucket" {
  provider = aws.us_west
  bucket   = "us-west-beanstalk-app-bucket"
}

resource "aws_s3_object" "us_west_object" {
  provider = aws.us_west
  bucket   = aws_s3_bucket.us_west_bucket.id
  key      = "beanstalk/app-v1.zip"
  source   = "app-v1.zip"
}

resource "aws_elastic_beanstalk_application" "us_west_app" {
  provider    = aws.us_west
  name        = "us-west-beanstalk-app"
  description = "Elastic Beanstalk application in US West region"
}

resource "aws_elastic_beanstalk_application_version" "us_west_version" {
  provider    = aws.us_west
  name        = "us-west-app-v1"
  application = aws_elastic_beanstalk_application.us_west_app.name
  bucket      = aws_s3_bucket.us_west_bucket.id
  key         = aws_s3_object.us_west_object.id
}

resource "aws_elastic_beanstalk_environment" "us_west_env" {
  provider            = aws.us_west
  name                = "us_west"
  application         = aws_elastic_beanstalk_application.us_west_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.us_west_version.name
}

# S3 Bucket and Application Version for EU Central Region
resource "aws_s3_bucket" "eu_central_bucket" {
  provider = aws.eu_central
  bucket   = "eu-central-beanstalk-app-bucket"
}

resource "aws_s3_object" "eu_central_object" {
  provider = aws.eu_central
  bucket   = aws_s3_bucket.eu_central_bucket.id
  key      = "beanstalk/app-v1.zip"
  source   = "app-v1.zip"
}

resource "aws_elastic_beanstalk_application" "eu_central_app" {
  provider    = aws.eu_central
  name        = "eu-central-beanstalk-app"
  description = "Elastic Beanstalk application in EU Central region"
}

resource "aws_elastic_beanstalk_application_version" "eu_central_version" {
  provider    = aws.eu_central
  name        = "eu-central-app-v1"
  application = aws_elastic_beanstalk_application.eu_central_app.name
  bucket      = aws_s3_bucket.eu_central_bucket.id
  key         = aws_s3_object.eu_central_object.id
}

resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  provider            = aws.eu_central
  name                = "eu_central"
  application         = aws_elastic_beanstalk_application.eu_central_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.eu_central_version.name
}

# Route53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# Route53 Records for Geolocation Routing
resource "aws_route53_record" "us_west_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "us-west.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.us_west_env.endpoint_url]

  set_identifier = "us-west"
  geolocation_routing_policy {
    continent = "North America"
  }
}

resource "aws_route53_record" "eu_central_record" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "eu-central.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.eu_central_env.endpoint_url]

  set_identifier = "eu-central"
  geolocation_routing_policy {
    continent = "Europe"
  }
}