
# ----------------------------------------
# Auto Scaling Group Metrics Collection
# ----------------------------------------

resource "aws_autoscaling_group" "app" {
  name = "${var.project_name}-app-asg"

  min_size         = 2
  desired_capacity = 2
  max_size         = 4

  vpc_zone_identifier = aws_subnet.app[*].id

  metrics_granularity = "1Minute"

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
    }
  }

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  health_check_type = "EC2"

  tag {
    key                 = "Name"
    value               = "${var.project_name}-app-asg-instance"
    propagate_at_launch = true
  }

  depends_on = [
    aws_cloudwatch_log_group.system_logs,
    aws_cloudwatch_log_group.nginx_logs,
    aws_iam_role_policy_attachment.cloudwatch
  ]
}

# ----------------------------------------
# Scale Out Policy
# ----------------------------------------

resource "aws_autoscaling_policy" "scale_out" {
  name                   = "${var.project_name}-scale-out"
  autoscaling_group_name = aws_autoscaling_group.app.name

  adjustment_type    = "ChangeInCapacity"
  scaling_adjustment = 1
  cooldown           = 300
}

# ----------------------------------------
# Scale In Policy
# ----------------------------------------

resource "aws_autoscaling_policy" "scale_in" {
  name                   = "${var.project_name}-scale-in"
  autoscaling_group_name = aws_autoscaling_group.app.name

  adjustment_type    = "ChangeInCapacity"
  scaling_adjustment = -1
  cooldown           = 300
}

# ----------------------------------------
# High CPU Alarm - Scale Out
# ----------------------------------------

resource "aws_cloudwatch_metric_alarm" "scale_out_alarm" {
  alarm_name          = "${var.project_name}-scale-out-alarm"
  alarm_description   = "Scale out when average ASG CPU exceeds 70%."
  comparison_operator = "GreaterThanThreshold"

  evaluation_periods  = 2
  datapoints_to_alarm = 2

  metric_name = "CPUUtilization"
  namespace   = "AWS/EC2"
  period      = 120
  statistic   = "Average"
  threshold   = 70

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }

  alarm_actions = [
    aws_autoscaling_policy.scale_out.arn
  ]
}

# ----------------------------------------
# Low CPU Alarm - Scale In
# ----------------------------------------

resource "aws_cloudwatch_metric_alarm" "scale_in_alarm" {
  alarm_name          = "${var.project_name}-scale-in-alarm"
  alarm_description   = "Scale in when average ASG CPU stays below 30%."
  comparison_operator = "LessThanThreshold"

  evaluation_periods  = 3
  datapoints_to_alarm = 3

  metric_name = "CPUUtilization"
  namespace   = "AWS/EC2"
  period      = 120
  statistic   = "Average"
  threshold   = 30

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }

  alarm_actions = [
    aws_autoscaling_policy.scale_in.arn
  ]
}
