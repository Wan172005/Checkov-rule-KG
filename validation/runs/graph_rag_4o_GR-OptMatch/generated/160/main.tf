provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "example_metric_alarm" {
  alarm_name          = "high_cpu_utilization_alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80

  alarm_description         = "Alarm triggered when EC2 instance CPU utilization exceeds 80% for 2 consecutive periods."
  insufficient_data_actions = []
}