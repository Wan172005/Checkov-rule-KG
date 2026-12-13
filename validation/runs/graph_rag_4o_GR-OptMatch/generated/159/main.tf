# AWS Provider Configuration
provider "aws" {
  region = "us-east-1"
}

# SNS Topic for Alarm Actions
resource "aws_sns_topic" "alarm_topic" {
  name = "cloudwatch-alarm-topic"
}

# CloudWatch Metric Alarm 1
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name                = "HighCPUUtilization"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  evaluation_periods        = 2
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/EC2"
  period                    = 120
  statistic                 = "Average"
  threshold                 = 80
  alarm_description         = "Alarm for high CPU utilization"
  alarm_actions             = [aws_sns_topic.alarm_topic.arn]
  insufficient_data_actions = []
  ok_actions                = [aws_sns_topic.alarm_topic.arn]
}

# CloudWatch Metric Alarm 2
resource "aws_cloudwatch_metric_alarm" "disk_space_low" {
  alarm_name                = "LowDiskSpace"
  comparison_operator       = "LessThanOrEqualToThreshold"
  evaluation_periods        = 2
  metric_name               = "FreeStorageSpace"
  namespace                 = "AWS/RDS"
  period                    = 300
  statistic                 = "Average"
  threshold                 = 2000000000
  alarm_description         = "Alarm for low disk space"
  alarm_actions             = [aws_sns_topic.alarm_topic.arn]
  insufficient_data_actions = []
  ok_actions                = [aws_sns_topic.alarm_topic.arn]
}

# CloudWatch Composite Alarm
resource "aws_cloudwatch_composite_alarm" "example" {
  alarm_name        = "CompositeAlarmExample"
  alarm_description = "This composite alarm triggers when either CPU utilization is high or disk space is low."
  alarm_actions     = [aws_sns_topic.alarm_topic.arn]

  # Composite Alarm Rule
  alarm_rule = <<EOF
ALARM(${aws_cloudwatch_metric_alarm.cpu_high.alarm_name}) OR
ALARM(${aws_cloudwatch_metric_alarm.disk_space_low.alarm_name})
EOF
}