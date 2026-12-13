provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "basic_instance" {
  name              = "basic-lightsail-instance"
  availability_zone = "us-east-1b"
  blueprint_id      = "amazon_linux_2"
  bundle_id         = "nano_3_0"
  user_data         = "sudo yum install -y httpd && sudo systemctl start httpd && sudo systemctl enable httpd && echo '<h1>Deployed via Terraform</h1>' | sudo tee /var/www/html/index.html"

  tags = {
    Environment = "Development"
    Project     = "LightsailBasic"
  }
}