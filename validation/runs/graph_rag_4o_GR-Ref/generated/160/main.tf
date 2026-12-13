# Provider Configuration
provider "aws" {
  region = "us-east-1" # Specify the AWS region
}

# SNS Topic for Alarm Notifications
resource "aws_sns_topic" "alarm_notifications" {
  name = "cloudwatch-alarm-notifications"
}

# CloudWatch Metric Alarm
resource "aws_cloudwatch_metric_alarm" "cpu_utilization_alarm" {
  alarm_name                = "HighCPUUtilization"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  evaluation_periods        = 2
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/EC2"
  period                    = 300
  statistic                 = "Average"
  threshold                 = 80
  alarm_description         = "Alarm triggered when EC2 instance CPU utilization exceeds 80% for 2 consecutive periods."
  alarm_actions             = [aws_sns_topic.alarm_notifications.arn]
  insufficient_data_actions = []
  ok_actions                = []
}