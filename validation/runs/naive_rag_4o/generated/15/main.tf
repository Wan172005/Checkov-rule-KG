provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "eb_ec2_role" {
  name               = "eb_ec2_role"
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      }
    }
  ]
}
EOF
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_elastic_beanstalk_application" "app" {
  name        = "my-app"
  description = "Elastic Beanstalk application for production and staging environments"
}

resource "aws_elastic_beanstalk_application_version" "prod_version" {
  application = aws_elastic_beanstalk_application.app.name
  name        = "prod-version"
  bucket      = "my-app-bucket"
  key         = "prod-app.zip"
}

resource "aws_elastic_beanstalk_application_version" "staging_version" {
  application = aws_elastic_beanstalk_application.app.name
  name        = "staging-version"
  bucket      = "my-app-bucket"
  key         = "staging-app.zip"
}

resource "aws_db_instance" "prod_db" {
  identifier              = "prod-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "prod_db"
  username                = "admin"
  password                = "prod_password"
  skip_final_snapshot     = true
  publicly_accessible     = false
}

resource "aws_db_instance" "staging_db" {
  identifier              = "staging-db-instance"
  allocated_storage       = 20
  engine                  = "mysql"
  engine_version          = "8.0"
  instance_class          = "db.t3.micro"
  name                    = "staging_db"
  username                = "admin"
  password                = "staging_password"
  skip_final_snapshot     = true
  publicly_accessible     = false
}

resource "aws_elastic_beanstalk_environment" "prod_env" {
  name                = "prod-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.prod_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.prod_db.address
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_NAME"
    value     = aws_db_instance.prod_db.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_USER"
    value     = aws_db_instance.prod_db.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = aws_db_instance.prod_db.password
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}

resource "aws_elastic_beanstalk_environment" "staging_env" {
  name                = "staging-environment"
  application         = aws_elastic_beanstalk_application.app.name
  solution_stack_name = "64bit Amazon Linux 2 v3.4.6 running Python 3.8"
  version_label       = aws_elastic_beanstalk_application_version.staging_version.name

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.staging_db.address
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_NAME"
    value     = aws_db_instance.staging_db.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_USER"
    value     = aws_db_instance.staging_db.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = aws_db_instance.staging_db.password
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.eb_ec2_profile.name
  }
}