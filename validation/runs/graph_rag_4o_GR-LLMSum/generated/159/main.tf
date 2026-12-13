provider "aws" {
  region = "us-east-1"
}

# SNS Topic for Alarm Actions
resource "aws_sns_topic" "example" {
  name = "example-sns-topic"
}

# Metric Alarm Alpha
resource "aws_cloudwatch_metric_alarm" "alpha" {
  alarm_name          = "alpha-metric-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Monitors EC2 CPU utilization for Alpha instance"
  insufficient_data_actions = []
}

# Metric Alarm Bravo
resource "aws_cloudwatch_metric_alarm" "bravo" {
  alarm_name          = "bravo-metric-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "DiskReadOps"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Sum"
  threshold           = 100
  alarm_description   = "Monitors EC2 Disk Read Operations for Bravo instance"
  insufficient_data_actions = []
}

# Composite Alarm
resource "aws_cloudwatch_composite_alarm" "example" {
  alarm_name        = "example-composite-alarm"
  alarm_description = "This composite alarm evaluates Alpha and Bravo metric alarms."

  alarm_actions = [aws_sns_topic.example.arn]
  ok_actions    = [aws_sns_topic.example.arn]

  alarm_rule = <<EOF
ALARM(${aws_cloudwatch_metric_alarm.alpha.alarm_name}) OR
ALARM(${aws_cloudwatch_metric_alarm.bravo.alarm_name})
EOF
}