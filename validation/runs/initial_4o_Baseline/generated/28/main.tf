provider "aws" {
  region = "us-west-2"
}

resource "aws_iam_role" "elastic_beanstalk_service_role" {
  name               = "aws-elasticbeanstalk-service-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "eb_service_role_policy" {
  role       = aws_iam_role.elastic_beanstalk_service_role.name
  policy_arn = "arn:aws:iam::aws:policy/AWSElasticBeanstalkFullAccess"
}

resource "aws_iam_instance_profile" "eb_instance_profile" {
  name = "eb-instance-profile"
  role = aws_iam_role.elastic_beanstalk_service_role.name
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-application"
  description = "My Elastic Beanstalk Application"
}

resource "aws_elastic_beanstalk_environment" "my_env" {
  name                = "my-env"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"
  
  settings {
    namespace = "aws:autoscaling:launchconfiguration"
    option_name = "IamInstanceProfile"
    value = aws_iam_instance_profile.eb_instance_profile.name
  }

  settings {
    namespace = "aws:elasticbeanstalk:environment"
    option_name = "EnvironmentType"
    value = "LoadBalanced"
  }
}