provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "high_cpu_alarm" {
  alarm_name          = "High CPU Alarm"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name        = "CPUUtilization"
  namespace          = "AWS/EC2"
  period             = 300
  statistic          = "Average"
  threshold          = 80
  alarm_description  = "This alarm fires when the CPU utilization exceeds 80%."
  dimensions = {
    InstanceId = aws_instance.example.id
  }
  alarm_actions = [aws_sns_topic.example.arn]
}

resource "aws_instance" "example" {
  ami           = "ami-12345678" # Replace with a valid AMI ID
  instance_type = "t2.micro"
}

resource "aws_sns_topic" "example" {
  name = "example-sns-topic"
}