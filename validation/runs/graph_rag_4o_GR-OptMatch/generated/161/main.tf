provider "aws" {
  region = "us-west-2"
}

resource "aws_cloudwatch_metric_alarm" "foobar" {
  alarm_name                = "foobar"
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  evaluation_periods        = 2
  metric_name               = "CPUUtilization"
  namespace                 = "AWS/EC2"
  period                    = 120
  statistic                 = "Average"
  threshold                 = 80
  alarm_description         = "This metric monitors EC2 CPU utilization and triggers when it exceeds 80% for two consecutive 2-minute periods."
  insufficient_data_actions = []
}