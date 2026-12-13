provider "aws" {
  region = "us-east-1"
}

resource "aws_sagemaker_human_task_ui" "example" {
  human_task_ui_name = "example-human-task-ui"

  ui_template {
    content = <<EOT
<h1>TEST</h1>
EOT
  }
}