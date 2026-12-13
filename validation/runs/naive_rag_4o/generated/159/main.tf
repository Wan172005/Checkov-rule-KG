provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "example_metric_alarm_1" {
  alarm_name          = "ExampleMetricAlarm1"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm for high CPU utilization"
}

resource "aws_cloudwatch_metric_alarm" "example_metric_alarm_2" {
  alarm_name          = "ExampleMetricAlarm2"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = 1
  metric_name         = "DiskSpaceUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = 20
  alarm_description   = "Alarm for low disk space utilization"
}

resource "aws_cloudwatch_composite_alarm" "example_composite_alarm" {
  alarm_name        = "ExampleCompositeAlarm"
  alarm_description = "Composite alarm based on multiple metric alarms"
  alarm_rule        = <<EOF
ALARM("ExampleMetricAlarm1") OR ALARM("ExampleMetricAlarm2")
EOF
  ok_actions = [
    "arn:aws:sns:us-east-1:123456789012:ok-action-topic"
  ]
  alarm_actions = [
    "arn:aws:sns:us-east-1:123456789012:alarm-action-topic"
  ]
  insufficient_data_actions = [
    "arn:aws:sns:us-east-1:123456789012:insufficient-data-action-topic"
  ]
}