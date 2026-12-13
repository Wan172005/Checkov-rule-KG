provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

resource "aws_sagemaker_human_task_ui" "example" {
  human_task_ui_name = "example-human-task-ui"

  ui_template {
    content = file("sagemaker-human-task-ui-template.html") # Reads the HTML content from the specified file
  }

  tags = {
    Environment = "Development"
    Project     = "SageMakerHumanTaskUI"
  }
}