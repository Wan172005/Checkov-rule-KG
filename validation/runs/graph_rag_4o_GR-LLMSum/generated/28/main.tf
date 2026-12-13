provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "beanstalk_service" {
  name = "beanstalk-service-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole",
        Effect = "Allow",
        Principal = {
          Service = "elasticbeanstalk.amazonaws.com"
        }
      }
    ]
  })

  tags = {
    Name = "beanstalk-service-role"
  }
}

resource "aws_elastic_beanstalk_application" "example" {
  name        = "example-beanstalk-app"
  description = "An example Elastic Beanstalk application"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 50
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Development"
    Project     = "ElasticBeanstalkExample"
  }
}

resource "aws_elastic_beanstalk_configuration_template" "example_template" {
  name                = "example-config-template"
  application         = aws_elastic_beanstalk_application.example.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "InstanceType"
    value     = "t2.micro"
  }

  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "SingleInstance"
  }
}