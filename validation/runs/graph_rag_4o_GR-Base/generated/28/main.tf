provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "beanstalk_service" {
  name               = "beanstalk-service-role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "elasticbeanstalk.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "beanstalk_service_policy" {
  role       = aws_iam_role.beanstalk_service.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSElasticBeanstalkEnhancedHealth"
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-elastic-beanstalk-app"
  description = "Elastic Beanstalk application for demonstration purposes"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 128
    delete_source_from_s3 = true
  }
}

resource "aws_elastic_beanstalk_configuration_template" "my_template" {
  name                = "my-app-template"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
}

resource "aws_elastic_beanstalk_environment" "my_environment" {
  name                = "my-app-environment"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.3.6 running Python 3.8"
  template_name       = aws_elastic_beanstalk_configuration_template.my_template.name
}