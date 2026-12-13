provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

provider "aws" {
  alias  = "eu_west_1"
  region = "eu-west-1"
}

resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "ec2.amazonaws.com" }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile3"
  role = aws_iam_role.eb_ec2_role.name
}

# Elastic Beanstalk Application and Environment in us-east-1
resource "aws_elastic_beanstalk_application" "myapp_us_east" {
  provider = aws.us_east_1
  name     = "myapp_us_east"
}

resource "aws_elastic_beanstalk_environment" "myenv_us_east" {
  provider                = aws.us_east_1
  name                    = "myenv_us_east"
  application             = aws_elastic_beanstalk_application.myapp_us_east.name
  solution_stack_name     = "64bit Amazon Linux 2 v3.4.10 running Python 3.8"
  instance_profile        = aws_iam_instance_profile.eb_ec2_profile.name
}

# RDS Database in us-east-1
resource "aws_db_instance" "main_db_us_east" {
  provider               = aws.us_east_1
  identifier             = "main_db_us_east"
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  name                   = "maindb"
  username               = "admin"
  password               = "password123"
  publicly_accessible    = false
  skip_final_snapshot    = true
}

# Elastic Beanstalk Application and Environment in eu-west-1
resource "aws_elastic_beanstalk_application" "myapp_eu_west" {
  provider = aws.eu_west_1
  name     = "myapp_eu_west"
}

resource "aws_elastic_beanstalk_environment" "myenv_eu_west" {
  provider                = aws.eu_west_1
  name                    = "myenv_eu_west"
  application             = aws_elastic_beanstalk_application.myapp_eu_west.name
  solution_stack_name     = "64bit Amazon Linux 2 v3.4.10 running Python 3.8"
  instance_profile        = aws_iam_instance_profile.eb_ec2_profile.name
}

# RDS Database in eu-west-1
resource "aws_db_instance" "main_db_eu_west" {
  provider               = aws.eu_west_1
  identifier             = "main_db_eu_west"
  allocated_storage      = 20
  engine                 = "mysql"
  engine_version         = "8.0"
  instance_class         = "db.t3.micro"
  name                   = "maindb"
  username               = "admin"
  password               = "password123"
  publicly_accessible    = false
  skip_final_snapshot    = true
}

# Route 53 Hosted Zone
resource "aws_route53_zone" "main_zone" {
  name = "example.com"
}

# Route 53 Record for us-east-1
resource "aws_route53_record" "us_east_1" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name    = "us-east-1.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.myenv_us_east.cname
    zone_id                = aws_elastic_beanstalk_environment.myenv_us_east.id
    evaluate_target_health = true
  }
  latency_routing_policy {
    region = "us-east-1"
  }
}

# Route 53 Record for eu-west-1
resource "aws_route53_record" "eu_west_1" {
  zone_id = aws_route53_zone.main_zone.zone_id
  name    = "eu-west-1.example.com"
  type    = "A"
  alias {
    name                   = aws_elastic_beanstalk_environment.myenv_eu_west.cname
    zone_id                = aws_elastic_beanstalk_environment.myenv_eu_west.id
    evaluate_target_health = true
  }
  latency_routing_policy {
    region = "eu-west-1"
  }
}