provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "foobar" {
  alarm_name          = "foobar"
  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 120
  evaluation_periods  = 1
  threshold           = 75
  comparison_operator = "GreaterThanOrEqualToThreshold"

  actions_enabled = false

  dimensions = {
    InstanceId = "i-1234567890abcdef0" # Replace with a valid EC2 instance ID
  }
}

resource "aws_route53_health_check" "example" {
  type                          = "CLOUDWATCH_METRIC"
  cloudwatch_alarm_name         = aws_cloudwatch_metric_alarm.foobar.alarm_name
  cloudwatch_alarm_region       = "us-east-1"
  insufficient_data_health_status = "Healthy"

  tags = {
    Name = "route53-health-check"
  }
}