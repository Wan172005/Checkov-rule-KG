provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "example" {
  alarm_name          = "high_cpu_utilization_alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Triggers when CPU utilization exceeds 80% for 2 consecutive periods."
  
  alarm_actions = [
    "arn:aws:sns:us-east-1:123456789012:cpu-alarm-notifications"
  ]
}