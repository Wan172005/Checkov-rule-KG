provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "primary" {
  name = "example.com"
}

# IAM Instance Profile
resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_profile3"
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

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile3"
  role = aws_iam_role.eb_ec2_role.name
}

# Elastic Beanstalk Applications
resource "aws_elastic_beanstalk_application" "us_east_app" {
  provider    = aws.us_east_1
  name        = "myapp_us_east"
  description = "Elastic Beanstalk application in us-east-1"
}

resource "aws_elastic_beanstalk_application" "eu_west_app" {
  provider    = aws.eu_west_1
  name        = "myapp_eu_west"
  description = "Elastic Beanstalk application in eu-west-1"
}

# Elastic Beanstalk Environments
resource "aws_elastic_beanstalk_environment" "us_east_env" {
  provider            = aws.us_east_1
  name                = "myenv_us_east"
  application         = aws_elastic_beanstalk_application.us_east_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

resource "aws_elastic_beanstalk_environment" "eu_west_env" {
  provider            = aws.eu_west_1
  name                = "myenv_eu_west"
  application         = aws_elastic_beanstalk_application.eu_west_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

# RDS Databases
resource "aws_db_instance" "us_east_db" {
  provider            = aws.us_east_1
  identifier          = "main_db_us_east"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
}

resource "aws_db_instance" "eu_west_db" {
  provider            = aws.eu_west_1
  identifier          = "main_db_eu_west"
  allocated_storage   = 20
  engine              = "mysql"
  engine_version      = "8.0"
  instance_class      = "db.t3.micro"
  username            = "admin"
  password            = "password123"
  publicly_accessible = false
  skip_final_snapshot = true
}

# Route 53 Records
resource "aws_route53_record" "us_east_alias" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "us-east-1.example.com"
  type    = "A"

  alias {
    name                   = aws_elastic_beanstalk_environment.us_east_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.us_east_env.endpoint_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "eu_west_alias" {
  zone_id = aws_route53_zone.primary.zone_id
  name    = "eu-west-1.example.com"
  type    = "A"

  alias {
    name                   = aws_elastic_beanstalk_environment.eu_west_env.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.eu_west_env.endpoint_zone_id
    evaluate_target_health = true
  }
}