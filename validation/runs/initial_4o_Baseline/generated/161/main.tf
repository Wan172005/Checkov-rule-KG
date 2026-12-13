provider "aws" {
  region = "us-west-2"
}

resource "aws_cloudwatch_metric_alarm" "foobar" {
  alarm_name          = "foobar"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name        = "CPUUtilization"
  namespace          = "AWS/EC2"
  period             = 120
  statistic          = "Average"
  threshold          = 80
  alarm_description  = "Alarm when CPU utilization is greater than or equal to 80% for two consecutive periods"
  insufficient_data_actions = []
  
  dimensions = {
    InstanceId = "*" // To monitor all EC2 instances in account
  }
}