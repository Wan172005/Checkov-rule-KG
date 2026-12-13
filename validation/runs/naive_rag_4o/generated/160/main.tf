provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "cpu_utilization_alarm" {
  alarm_name          = "HighCPUUtilizationAlarm"
  alarm_description   = "This alarm triggers if the CPU utilization exceeds 80% for 2 consecutive periods of 5 minutes."
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  actions_enabled     = true

  # Replace with your SNS topic ARN for alarm actions
  alarm_actions = [
    "arn:aws:sns:us-east-1:123456789012:HighCPUAlarmTopic"
  ]

  treat_missing_data = "breaching"
  tags = {
    Environment = "Production"
    Application = "WebApp"
  }
}