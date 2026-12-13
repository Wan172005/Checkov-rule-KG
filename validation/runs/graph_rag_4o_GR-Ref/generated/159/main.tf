provider "aws" {
  region = "us-east-1"
}

# SNS Topic for Alarm Notifications
resource "aws_sns_topic" "alarm_notifications" {
  name = "alarm-notifications-topic"
}

# CloudWatch Metric Alarm
resource "aws_cloudwatch_metric_alarm" "cpu_utilization_alarm" {
  alarm_name          = "high-cpu-utilization"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "Alarm for high CPU utilization on EC2 instances"

  # Actions to trigger when the alarm transitions to ALARM state
  alarm_actions = [aws_sns_topic.alarm_notifications.arn]
}

# CloudWatch Composite Alarm
resource "aws_cloudwatch_composite_alarm" "example_composite_alarm" {
  alarm_name        = "example-composite-alarm"
  alarm_description = "This composite alarm evaluates the state of the CPU utilization alarm"

  # Actions to trigger when the composite alarm transitions to ALARM state
  alarm_actions = [aws_sns_topic.alarm_notifications.arn]

  # Composite alarm rule: Trigger if the CPU utilization alarm is in ALARM state
  alarm_rule = <<EOF
ALARM(${aws_cloudwatch_metric_alarm.cpu_utilization_alarm.alarm_name})
EOF
}