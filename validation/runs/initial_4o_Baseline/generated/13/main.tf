provider "aws" {
  region = "us-west-2"
}

resource "aws_elastic_beanstalk_application" "us_west_app" {
  name        = "us-west-app"
  description = "Elastic Beanstalk application for US West"
}

resource "aws_elastic_beanstalk_environment" "us_west_env" {
  name                = "us-west-env"
  application         = aws_elastic_beanstalk_application.us_west_app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.8 running Python 3.8"

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "ENV_VAR"
    value     = "value"
  }
}

provider "aws" {
  region = "eu-central-1"
}

resource "aws_elastic_beanstalk_application" "eu_central_app" {
  name        = "eu-central-app"
  description = "Elastic Beanstalk application for EU Central"
}

resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  name                = "eu-central-env"
  application         = aws_elastic_beanstalk_application.eu_central_app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.8 running Python 3.8"

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "ENV_VAR"
    value     = "value"
  }
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_route53_record" "us_west_record" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "us-west.example.com"
  type     = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.us_west_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.us_west_env.id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "eu_central_record" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "eu-central.example.com"
  type     = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.eu_central_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.eu_central_env.id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "geo_redirect" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "app.example.com"
  type     = "A"
  geolocation {
    continent = "NA"
    country   = "US"
    state     = "CA"
  }
  alias {
    name                   = aws_elastic_beanstalk_environment.us_west_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.us_west_env.id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "geo_redirect_eu" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "app.example.com"
  type     = "A"
  geolocation {
    continent = "EU"
  }
  alias {
    name                   = aws_elastic_beanstalk_environment.eu_central_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.eu_central_env.id
    evaluate_target_health = true
  }
}