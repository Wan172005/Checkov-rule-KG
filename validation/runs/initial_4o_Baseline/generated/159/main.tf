provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "HighCPUUtilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name        = "CPUUtilization"
  namespace          = "AWS/EC2"
  period             = 300
  statistic          = "Average"
  threshold          = 80
  alarm_description  = "This alarm will trigger if CPU utilization exceeds 80%."
  dimensions = {
    InstanceId = "i-0123456789abcdef0"
  }
}

resource "aws_cloudwatch_metric_alarm" "high_memory" {
  alarm_name          = "HighMemoryUtilization"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name        = "MemoryUtilization"
  namespace          = "CWAgent"
  period             = 300
  statistic          = "Average"
  threshold          = 80
  alarm_description  = "This alarm will trigger if Memory utilization exceeds 80%."
  dimensions = {
    InstanceId = "i-0123456789abcdef0"
  }
}

resource "aws_cloudwatch_composite_alarm" "high_usage_alarm" {
  alarm_name          = "HighUsageAlarm"
  alarm_description   = "Composite alarm that triggers when either CPU or Memory utilization is high."
  alarm_rule          = "ALARM(high_cpu) || ALARM(high_memory)"
  evaluation_periods  = 1
  actions_enabled     = true
  
  alarm_actions = []
}