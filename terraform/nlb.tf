# Network Load Balancer — receives UDP NetFlow/IPFIX from ISP operators
# Replaces keepalived VRRP + dedicated VIPs used in on-prem deployment

resource "aws_lb" "ingest" {
  name               = "${var.project}-${var.environment}-nlb-ingest"
  load_balancer_type = "network"
  internal           = false
  subnets            = [aws_subnet.public_1a.id, aws_subnet.public_1b.id]

  enable_cross_zone_load_balancing = true

  tags = {
    Name        = "${var.project}-${var.environment}-nlb-ingest"
    Environment = var.environment
    Project     = var.project
  }
}

resource "aws_lb_target_group" "ingest" {
  name        = "${var.project}-${var.environment}-tg-ingest"
  port        = 4739
  protocol    = "UDP"
  vpc_id      = aws_vpc.main.id
  target_type = "instance"

  health_check {
    protocol = "TCP"
    port     = "9200"
  }

  tags = {
    Name        = "${var.project}-${var.environment}-tg-ingest"
    Environment = var.environment
    Project     = var.project
  }
}

# UDP listener — operators send flows to this NLB endpoint
# Port range 4739-4780 maps to individual operators (one port per operator)
resource "aws_lb_listener" "ingest_udp" {
  load_balancer_arn = aws_lb.ingest.arn
  port              = 4739
  protocol          = "UDP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ingest.arn
  }
}

resource "aws_lb_target_group_attachment" "ingest_0" {
  target_group_arn = aws_lb_target_group.ingest.arn
  target_id        = aws_instance.ingest[0].id
}

resource "aws_lb_target_group_attachment" "ingest_1" {
  target_group_arn = aws_lb_target_group.ingest.arn
  target_id        = aws_instance.ingest[1].id
}
