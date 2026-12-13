provider "aws" {
  region = "us-east-1"
}

# Us-East-1 Resources
resource "aws_elastic_beanstalk_application" "myapp_us_east" {
  name        = "myapp_us_east"
  description = "Elastic Beanstalk Application for US East"
}

resource "aws_elastic_beanstalk_environment" "myenv_us_east" {
  name                = "myenv_us_east"
  application         = aws_elastic_beanstalk_application.myapp_us_east.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_ENDPOINT"
    value     = aws_db_instance.main_db_us_east.endpoint
  }

  depends_on = [aws_db_instance.main_db_us_east]
}

resource "aws_db_instance" "main_db_us_east" {
  identifier = "main_db_us_east"
  engine     = "mysql"
  instance_class = "db.t2.micro"
  allocated_storage = 20
  username   = "admin"
  password   = "password123"
  db_name    = "mydb"
  publicly_accessible = true
  
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_iam_role" "eb_ec2_role_us_east" {
  name = "eb_ec2_role_us_east"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action    = "sts:AssumeRole"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Effect    = "Allow"
      Sid       = "
    }]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile3" {
  name = "eb_ec2_profile3"
  role = aws_iam_role.eb_ec2_role_us_east.name
}

resource "aws_route53_zone" "main_zone" {
  name = "example.com"
}

resource "aws_route53_record" "us_east_alias" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name     = "us-east"
  type     = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.myenv_us_east.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.myenv_us_east.cname
    evaluate_target_health = true
  }
}

provider "aws" {
  alias  = "eu"
  region = "eu-west-1"
}

# Eu-West-1 Resources
resource "aws_elastic_beanstalk_application" "myapp_eu_west" {
  provider = aws.eu
  name     = "myapp_eu_west"
  description = "Elastic Beanstalk Application for EU West"
}

resource "aws_elastic_beanstalk_environment" "myenv_eu_west" {
  provider = aws.eu
  name                = "myenv_eu_west"
  application         = aws_elastic_beanstalk_application.myapp_eu_west.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_ENDPOINT"
    value     = aws_db_instance.main_db_eu_west.endpoint
  }

  depends_on = [aws_db_instance.main_db_eu_west]
}

resource "aws_db_instance" "main_db_eu_west" {
  provider = aws.eu
  identifier = "main_db_eu_west"
  engine     = "mysql"
  instance_class = "db.t2.micro"
  allocated_storage = 20
  username   = "admin"
  password   = "password123"
  db_name    = "mydb"
  publicly_accessible = true

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_route53_record" "eu_west_alias" {
  provider = aws.eu
  zone_id  = aws_route53_zone.main_zone.zone_id
  name      = "eu-west"
  type      = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.myenv_eu_west.endpoint_url
    zone_id                = aws_elastic_beanstalk_environment.myenv_eu_west.cname
    evaluate_target_health = true
  }
}