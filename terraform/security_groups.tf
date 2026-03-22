# Elasticsearch inter-cluster communication
resource "aws_security_group" "elasticsearch" {
  name        = "${var.project}-${var.environment}-sg-elasticsearch"
  description = "Elasticsearch cluster internal traffic"
  vpc_id      = aws_vpc.main.id

  # ES HTTP API — intra-cluster + Kibana
  ingress {
    description = "Elasticsearch HTTP"
    from_port   = 9200
    to_port     = 9200
    protocol    = "tcp"
    self        = true
  }

  # ES transport — node-to-node communication
  ingress {
    description = "Elasticsearch transport"
    from_port   = 9300
    to_port     = 9300
    protocol    = "tcp"
    self        = true
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-sg-elasticsearch"
    Environment = var.environment
    Project     = var.project
  }
}

# Logstash ingest — receives UDP flows from NLB
resource "aws_security_group" "ingest" {
  name        = "${var.project}-${var.environment}-sg-ingest"
  description = "Logstash UDP flow ingestion ports"
  vpc_id      = aws_vpc.main.id

  # NetFlow/IPFIX UDP range used by operators
  ingress {
    description = "NetFlow/IPFIX UDP from NLB"
    from_port   = 4739
    to_port     = 4780
    protocol    = "udp"
    cidr_blocks = [aws_vpc.main.cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-sg-ingest"
    Environment = var.environment
    Project     = var.project
  }
}

# Kibana — receives traffic from ALB only
resource "aws_security_group" "kibana" {
  name        = "${var.project}-${var.environment}-sg-kibana"
  description = "Kibana access from ALB"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "Kibana from ALB"
    from_port       = 5601
    to_port         = 5601
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-sg-kibana"
    Environment = var.environment
    Project     = var.project
  }
}

# ALB — public HTTPS access to Kibana
resource "aws_security_group" "alb" {
  name        = "${var.project}-${var.environment}-sg-alb"
  description = "ALB HTTPS for Kibana"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.project}-${var.environment}-sg-alb"
    Environment = var.environment
    Project     = var.project
  }
}
