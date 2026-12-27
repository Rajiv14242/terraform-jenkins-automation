resource "aws_lb" "myLb" {
  name               = "my-load-balancer-${var.environment}"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.sg-alb.id]
  subnets            = aws_subnet.publicSubnet[*].id

  enable_deletion_protection = false

  #   access_logs {
  #     bucket  = aws_s3_bucket.lb_logs.id
  #     prefix  = "test-lb"
  #     enabled = true
  #   }

  tags = {
    Name = "myApplicationLoadBalancer-${var.environment}"
  }
}

resource "aws_lb_target_group" "my-target-group" {
  name     = "my-target-group-${var.environment}"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.my-vpc.id
  #    health_check {
  #     path                = "/"
  #     interval            = 30
  #     timeout             = 5
  #     healthy_threshold   = 2
  #     unhealthy_threshold = 2
  #   }

}

resource "aws_lb_listener" "my-lb-listner" {
  load_balancer_arn = aws_lb.myLb.arn
  port              = "80"
  protocol          = "HTTP"
  #   ssl_policy        = "ELBSecurityPolicy-2016-08"
  #   certificate_arn   = "arn:aws:iam::187416307283:server-certificate/test_cert_rab3wuqwgja25ct3n4jdj2tzu4"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.my-target-group.arn
  }
}