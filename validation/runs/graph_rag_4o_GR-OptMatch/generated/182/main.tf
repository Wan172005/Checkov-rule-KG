provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_human_task_ui" "example" {
  human_task_ui_name = "test-human-task-ui"

  ui_template {
    content = <<HTML
<h1>TEST</h1>
HTML
  }
}