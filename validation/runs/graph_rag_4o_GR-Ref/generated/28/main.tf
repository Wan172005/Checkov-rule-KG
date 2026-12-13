provider "aws" {
  region = "us-east-1"
}

# Create a VPC
resource "aws_vpc" "main" {
  cidr_block       = "10.0.0.0/16"
  enable_dns_support = true
  enable_dns_hostnames = true

  tags = {
    Name = "main-vpc"
  }
}

# Create a Subnet
resource "aws_subnet" "main" {
  vpc_id     = aws_vpc.main.id
  cidr_block = "10.0.1.0/24"

  tags = {
    Name = "main-subnet"
  }
}

# Create an IAM Role for Elastic Beanstalk Application Lifecycle
data "aws_iam_policy_document" "beanstalk_assume_role_policy" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["elasticbeanstalk.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "beanstalk_service" {
  name               = "beanstalk_service_role"
  assume_role_policy = data.aws_iam_policy_document.beanstalk_assume_role_policy.json

  tags = {
    Name = "beanstalk-service-role"
  }
}

# Create an Elastic Beanstalk Application
resource "aws_elastic_beanstalk_application" "my_app" {
  name        = "my-elastic-beanstalk-app"
  description = "An example Elastic Beanstalk application"

  appversion_lifecycle {
    service_role          = aws_iam_role.beanstalk_service.arn
    max_count             = 128
    delete_source_from_s3 = true
  }

  tags = {
    Environment = "Development"
  }
}

# Create an Elastic Beanstalk Configuration Template
resource "aws_elastic_beanstalk_configuration_template" "my_template" {
  name                = "my-app-template"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_role.beanstalk_service.name
  }

  setting {
    namespace = "aws:ec2:vpc"
    name      = "VPCId"
    value     = aws_vpc.main.id
  }

  setting {
    namespace = "aws:ec2:vpc"
    name      = "Subnets"
    value     = aws_subnet.main.id
  }

  tags = {
    Environment = "Development"
  }
}

# Create an Elastic Beanstalk Environment (Optional)
resource "aws_elastic_beanstalk_environment" "my_env" {
  name                = "my-app-environment"
  application         = aws_elastic_beanstalk_application.my_app.name
  solution_stack_name = "64bit Amazon Linux 2015.09 v2.0.8 running Go 1.4"
  template_name       = aws_elastic_beanstalk_configuration_template.my_template.name

  tags = {
    Environment = "Development"
  }
}