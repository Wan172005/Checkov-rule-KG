provider "aws" {
  region = "us-west-2"
}

resource "aws_db_instance" "my_db" {
  identifier        = "my-db-instance"
  engine           = "mysql"
  instance_class   = "db.t2.micro"
  allocated_storage = 20
  name             = "my_db"
  username         = "admin"
  password         = "password123"
  skip_final_snapshot = false
}

resource "aws_db_snapshot" "my_db_snapshot" {
  db_instance_identifier = aws_db_instance.my_db.id
  db_snapshot_identifier = "${var.environment}-snapshot-${formatdate("YYYYMMDD-HHMMSS", timestamp())}"

  depends_on = [aws_db_instance.my_db]
}

resource "aws_iam_role" "ec2_eb_role" {
  name = "ec2_eb_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_instance_profile" "ec2_eb_profile1" {
  name = "ec2_eb_profile1"
  role = aws_iam_role.ec2_eb_role.name
}

resource "aws_elastic_beanstalk_application" "my_app" {
  name = "my_app"
}

resource "aws_elastic_beanstalk_environment" "blue" {
  name                = "blue-env"
  application        = aws_elastic_beanstalk_application.my_app.name
  solution_stack     = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"
  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.my_db.address
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_NAME"
    value     = aws_db_instance.my_db.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_USER"
    value     = aws_db_instance.my_db.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = aws_db_instance.my_db.password
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.ec2_eb_profile1.name
  }
}

resource "aws_elastic_beanstalk_environment" "green" {
  name                = "green-env"
  application        = aws_elastic_beanstalk_application.my_app.name
  solution_stack     = "64bit Amazon Linux 2 v5.4.0 running Python 3.8"
  
  setting {
    namespace = "aws:elasticbeanstalk:environment"
    name      = "EnvironmentType"
    value     = "LoadBalanced"
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_HOST"
    value     = aws_db_instance.my_db.address
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_NAME"
    value     = aws_db_instance.my_db.name
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_USER"
    value     = aws_db_instance.my_db.username
  }

  setting {
    namespace = "aws:elasticbeanstalk:application:environment"
    name      = "DB_PASSWORD"
    value     = aws_db_instance.my_db.password
  }

  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    name      = "IamInstanceProfile"
    value     = aws_iam_instance_profile.ec2_eb_profile1.name
  }

  lifecycle {
    create_before_destroy = true
  }
}