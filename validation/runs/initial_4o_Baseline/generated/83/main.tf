provider "aws" {
  region = "us-east-1"
}

resource "aws_cloudwatch_metric_alarm" "foobar" {
  alarm_name                = "foobar"
  namespace                 = "AWS/EC2"
  metric_name               = "CPUUtilization"
  statistic                 = "Average"
  period                    = 120
  evaluation_periods        = 1
  threshold                 = 70
  comparison_operator       = "GreaterThanOrEqualToThreshold"
  alarm_description         = "Alarm for CPU utilization"
  actions_enabled           = false
  insufficient_data_actions = []
  ok_actions                = []
}

resource "aws_route53_health_check" "cpu_health_check" {
  health_check_id = aws_cloudwatch_metric_alarm.foobar.id
  type            = "CLOUDWATCH_METRIC"
  
  cloudwatch_alarm_configuration {
    alarm_name = aws_cloudwatch_metric_alarm.foobar.alarm_name
    insufficient_data_health_status = "Healthy"
  }
  
  tags = {
    Name = "CPU Health Check"
  }
}