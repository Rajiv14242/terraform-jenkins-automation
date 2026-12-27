resource "aws_autoscaling_group" "my-asg" {
  name                      = "my-asg-${var.environment}"
  max_size                  = var.max_size
  min_size                  = var.min_size
  health_check_grace_period = 300
  health_check_type         = "ELB"
  desired_capacity          = var.desired_capacity
  force_delete              = true
  target_group_arns         = [aws_lb_target_group.my-target-group.arn]
  #   placement_group           = aws_placement_group.test.id
  #   launch_configuration      = aws_launch_configuration.foobar.name
  launch_template {
    id      = aws_launch_template.myLaunchTemplate.id
    version = "$Latest"
  }
  vpc_zone_identifier = aws_subnet.privateSubnet[*].id
  #   instance_maintenance_policy {
  #     min_healthy_percentage = 90
  #     max_healthy_percentage = 120
  #   }

  #   initial_lifecycle_hook {
  #     name                 = "foobar"
  #     default_result       = "CONTINUE"
  #     heartbeat_timeout    = 2000
  #     lifecycle_transition = "autoscaling:EC2_INSTANCE_LAUNCHING"

  #     notification_metadata = jsonencode({
  #       foo = "bar"
  #     })

  #     notification_target_arn = "arn:aws:sqs:us-east-1:444455556666:queue1*"
  #     role_arn                = "arn:aws:iam::123456789012:role/S3Access"
  #   }

  tag {
    key                 = "Name"
    value               = "My auto scaling group-${var.environment}"
    propagate_at_launch = true
  }

  #   timeouts {
  #     delete = "15m"
  #   }


}


resource "aws_launch_template" "myLaunchTemplate" {
  name = "myLaunchTemplate-${var.environment}"
  #   security_group_names = [ aws_security_group.app-sg.id,aws_security_group.allow_ssh.id ]
  #   block_device_mappings {
  #     device_name = "/dev/sdf"

  #     ebs {
  #       volume_size = 20
  #     }
  #   }

  #   capacity_reservation_specification {
  #     capacity_reservation_preference = "open"
  #   }

  #   cpu_options {
  #     core_count       = 4
  #     threads_per_core = 2
  #   }

  #   credit_specification {
  #     cpu_credits = "standard"
  #   }

  #   disable_api_stop        = true
  #   disable_api_termination = true

  #   ebs_optimized = true

  #   iam_instance_profile {
  #     name = "test"
  #   }

  image_id = "ami-009021b1fbee28d00"

  #   instance_initiated_shutdown_behavior = "terminate"

  #   instance_market_options {
  #     market_type = "spot"
  #   }

  instance_type = var.instance_type

  #   kernel_id = "test"

  #   key_name = "test"

  #   license_specification {
  #     license_configuration_arn = "arn:aws:license-manager:eu-west-1:123456789012:license-configuration:lic-0123456789abcdef0123456789abcdef"
  #   }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  monitoring {
    enabled = true
  }

  #   network_performance_options {
  #     bandwidth_weighting = "vpc-1"
  #   }

  #   network_interfaces {
  #     associate_public_ip_address = true
  #   }

  #   placement {
  #     availability_zone = "us-west-2a"
  #   }

  #   ram_disk_id = "test"

  vpc_security_group_ids = [aws_security_group.app-sg.id, aws_security_group.allow_ssh.id]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "my-ec2-instance-asg-${var.environment}"
    }
  }

  user_data = filebase64("${path.module}/script/myScript.sh") #modify it
}

resource "aws_autoscaling_policy" "scaling-up" {
  name                   = "my-scaling-out-policy-${var.environment}"
  scaling_adjustment     = 1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.my-asg.name
}
resource "aws_autoscaling_policy" "scaling-in" {
  name                   = "my-scaling-in-policy-${var.environment}"
  scaling_adjustment     = -1
  adjustment_type        = "ChangeInCapacity"
  cooldown               = 300
  autoscaling_group_name = aws_autoscaling_group.my-asg.name
}

# Target Tracking Scaling Policy - CPU Utilization
resource "aws_autoscaling_policy" "target_tracking" {
  name                   = "target-tracking-policy-${var.environment}"
  autoscaling_group_name = aws_autoscaling_group.my-asg.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 70.0
  }
}

# CloudWatch Alarm for High CPU
resource "aws_cloudwatch_metric_alarm" "high_cpu" {
  alarm_name          = "high-cpu-utilization0-${var.environment}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = "80"
  alarm_description   = "This metric monitors ec2 cpu utilization"
  alarm_actions       = [aws_autoscaling_policy.scaling-up.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.my-asg.name
  }
}
resource "aws_cloudwatch_metric_alarm" "low_cpu" {
  alarm_name          = "low-cpu-utilization-${var.environment}"
  comparison_operator = "LessThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = "120"
  statistic           = "Average"
  threshold           = "20"
  alarm_description   = "This metric monitors ec2 cpu utilization"
  alarm_actions       = [aws_autoscaling_policy.scaling-in.arn]

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.my-asg.name
  }
}
