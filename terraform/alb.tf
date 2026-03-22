# Application Load Balancer — HTTPS access to Kibana for analysts
resource "aws_lb" "kibana" {
  name               = "${var.project}-${var.environment}-alb-kibana"
  load_balancer_type = "application"
  internal           = false
  security_groups    = [aws_security_group.alb.id]
  subnets            = [aws_subnet.public_1a.id, aws_subnet.public_1b.id]

  tags = {
    Name        = "${var.project}-${var.environment}-alb-kibana"
    Environment = var.environment
    Project     = var.project
  }
}

resource "aws_lb_target_group" "kibana" {
  name     = "${var.project}-${var.environment}-tg-kibana"
  port     = 5601
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  health_check {
    path                = "/api/status"
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name        = "${var.project}-${var.environment}-tg-kibana"
    Environment = var.environment
    Project     = var.project
  }
}

resource "aws_lb_listener" "kibana_https" {
  load_balancer_arn = aws_lb.kibana.arn
  port              = 443
  protocol          = "HTTPS"
  # certificate_arn = "arn:aws:acm:..." # Add ACM cert ARN

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.kibana.arn
  }
}

resource "aws_lb_target_group_attachment" "kibana" {
  target_group_arn = aws_lb_target_group.kibana.arn
  target_id        = aws_instance.kibana.id
  port             = 5601
}
