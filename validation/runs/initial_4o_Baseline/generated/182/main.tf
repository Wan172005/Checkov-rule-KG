provider "aws" {
  region = "us-east-1"
}

resource "aws_iam_role" "sagemaker_human_task_ui_role" {
  name = "sagemaker_human_task_ui_role"

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "sagemaker.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF
}

resource "aws_s3_bucket" "sagemaker_bucket" {
  bucket = "sagemaker-human-task-ui-bucket"
  acl    = "private"
}

resource "aws_s3_bucket_object" "html_template" {
  bucket = aws_s3_bucket.sagemaker_bucket.bucket
  key    = "sagemaker-human-task-ui-template.html"
  source = <<EOF
<h1>
    TEST
</h1>
EOF
}

resource "aws_sagemaker_human_task_ui" "example" {
  human_task_ui_name = "example-human-task-ui"
  human_task_ui_content = aws_s3_bucket_object.html_template.bucket
  human_task_ui_template_s3_uri = "s3://${aws_s3_bucket.sagemaker_bucket.bucket}/sagemaker-human-task-ui-template.html"
  role_arn = aws_iam_role.sagemaker_human_task_ui_role.arn
}