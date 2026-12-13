provider "aws" {
  region = "us-east-1"
}

resource "aws_lightsail_instance" "example" {
  name              = "example-instance"
  availability_zone = "us-east-1a"
  blueprint_id     = "ubuntu_20_04"
  bundle_id        = "micro_2_0"

  tags = {
    Name = "example-instance"
  }

  # Enable automatic snapshots
  user_data = <<-EOF
              #!/bin/bash
              echo "Enabling automatic snapshots"
              aws lightsail put-instance-metric-alarms --instance-name ${self.name} --metric-name CPUUtilization --threshold 75 --period 300 --evaluation-periods 1 --statistic Average --comparison-operator GreaterThanThreshold --alarm-actions arn:aws:sns:us-east-1:123456789012:my-topic
              EOF
}

resource "aws_lightsail_instance_snapshot" "example_snapshot" {
  instance_name = aws_lightsail_instance.example.name
  snapshot_name = "example-snapshot"

  depends_on = [aws_lightsail_instance.example]
}