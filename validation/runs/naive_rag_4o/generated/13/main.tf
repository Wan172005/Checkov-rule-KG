provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "beanstalk_role" {
  name               = "beanstalk-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "beanstalk_policy_attachment" {
  role       = aws_iam_role.beanstalk_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
}

resource "aws_elastic_beanstalk_application" "us_west_app" {
  name        = "us-west-app"
  description = "Elastic Beanstalk application in US West (Oregon)"
}

resource "aws_elastic_beanstalk_environment" "us_west_env" {
  name                = "us_west"
  application         = aws_elastic_beanstalk_application.us_west_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  settings = [
    {
      namespace = "aws:autoscaling:launchconfiguration"
      option_name = "IamInstanceProfile"
      value = aws_iam_role.beanstalk_role.name
    }
  ]
}

provider "aws" {
  alias  = "eu_central"
  region = "eu-central-1"
}

resource "aws_iam_role" "beanstalk_role_eu" {
  provider           = aws.eu_central
  name               = "beanstalk-role-eu"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "beanstalk_policy_attachment_eu" {
  provider   = aws.eu_central
  role       = aws_iam_role.beanstalk_role_eu.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkManagedUpdatesCustomerRolePolicy"
}

resource "aws_elastic_beanstalk_application" "eu_central_app" {
  provider    = aws.eu_central
  name        = "eu-central-app"
  description = "Elastic Beanstalk application in EU Central (Frankfurt)"
}

resource "aws_elastic_beanstalk_environment" "eu_central_env" {
  provider           = aws.eu_central
  name               = "eu_central"
  application        = aws_elastic_beanstalk_application.eu_central_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  settings = [
    {
      namespace = "aws:autoscaling:launchconfiguration"
      option_name = "IamInstanceProfile"
      value = aws_iam_role.beanstalk_role_eu.name
    }
  ]
}

resource "aws_route53_zone" "main_zone" {
  name = "example.com"
}

resource "aws_route53_record" "us_west_record" {
  zone_id = aws_route53_zone.main_zone.id
  name    = "us-west.example.com"
  type    = "A"
  ttl     = 300
  records = [aws_elastic_beanstalk_environment.us_west_env.endpoint_url]

  set_identifier = "us-west"
  geolocation_routing_policy {
    continent = "NA"
  }
}

resource "aws_route53_record" "eu_central_record" {
  provider = aws.eu_central
  zone_id  = aws_route53_zone.main_zone.id
  name     = "eu-central.example.com"
  type     = "A"
  ttl      = 300
  records  = [aws_elastic_beanstalk_environment.eu_central_env.endpoint_url]

  set_identifier = "eu-central"
  geolocation_routing_policy {
    continent = "EU"
  }
}