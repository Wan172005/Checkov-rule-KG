provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "my_zone" {
  name = "example.com"
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "myapp"
  description = "My Elastic Beanstalk Application"
}

resource "aws_elastic_beanstalk_environment" "my_env" {
  name                = "myenv"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.4 running Python 3.8"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    option_name = "IamInstanceProfile"
    value = aws_iam_instance_profile.eb_ec2_profile1.arn
  }
}

resource "aws_db_instance" "my_db" {
  identifier = "myapp_db"
  engine     = "mysql"
  instance_class = "db.t3.micro"
  allocated_storage = 20
  username = "admin"
  password = "password123"
  db_name = "myapp"
  skip_final_snapshot = true
}

resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Effect = "Allow"
      Sid = "
    }]
  })
}

resource "aws_iam_instance_profile" "eb_ec2_profile1" {
  name = "eb_ec2_profile1"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_route53_record" "my_record" {
  zone_id = aws_route53_zone.my_zone.zone_id
  name     = "www.example.com"
  type     = "CNAME"
  ttl      = 300
  records   = [aws_elastic_beanstalk_environment.my_env.endpoint_url]
}