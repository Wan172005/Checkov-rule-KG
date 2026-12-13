provider "aws" {
  region = "us-east-1"
}

resource "aws_sns_topic" "alarm_notifications" {
  name = "cloudwatch-alarm-notifications"
}

resource "aws_cloudwatch_metric_alarm" "alpha" {
  alarm_name          = "alpha-metric-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors EC2 CPU utilization for alpha instance"
}

resource "aws_cloudwatch_metric_alarm" "bravo" {
  alarm_name          = "bravo-metric-alarm"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 85
  alarm_description   = "This metric monitors EC2 CPU utilization for bravo instance"
}

resource "aws_cloudwatch_composite_alarm" "example" {
  alarm_name        = "example-composite-alarm"
  alarm_description = "This composite alarm evaluates the state of alpha and bravo metric alarms."

  alarm_actions = [aws_sns_topic.alarm_notifications.arn]
  ok_actions    = [aws_sns_topic.alarm_notifications.arn]

  alarm_rule = <<EOF
ALARM(${aws_cloudwatch_metric_alarm.alpha.alarm_name}) OR
ALARM(${aws_cloudwatch_metric_alarm.bravo.alarm_name})
EOF
}