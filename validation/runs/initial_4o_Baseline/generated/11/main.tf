provider "aws" {
  region = "us-east-1"
}

resource "aws_route53_zone" "main" {
  name = "example.com"
}

resource "aws_elastic_beanstalk_application" "myapp" {
  name = "myapp"
}

resource "aws_elastic_beanstalk_environment" "eb-env" {
  name                = "eb-env"
  application        = aws_elastic_beanstalk_application.myapp.name
  solution_stack     = "64bit Amazon Linux 2 v5.4.0 running Python 3.8" # Update as necessary
  
  setting {
    namespace = "aws:autoscaling:launchconfiguration"
    option_name = "IamInstanceProfile"
    value = aws_iam_instance_profile.eb_ec2_profile.name
  }
}

resource "aws_iam_role" "eb_ec2_role" {
  name = "eb_ec2_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_iam_instance_profile" "eb_ec2_profile" {
  name = "eb_ec2_profile"
  role = aws_iam_role.eb_ec2_role.name
}

resource "aws_s3_bucket" "example_bucket" {
  bucket = "unique-example-bucket-123456" # Ensure this name is globally unique
}

resource "aws_s3_bucket_object" "examplebucket_object" {
  bucket = aws_s3_bucket.example_bucket.bucket
  key    = "examplebucket_object"
  source = "path/to/local/file" # Specify the path to the local file
}

resource "aws_route53_record" "eb_cname" {
  zone_id = aws_route53_zone.main.zone_id
  name     = "app"
  type     = "CNAME"
  ttl      = 300
  records  = [aws_elastic_beanstalk_environment.eb-env.endpoint_url]
}