# ── Master nodes (dedicated, no data/ingest role) ───────────────────────────

resource "aws_instance" "master" {
  count = 2

  ami                    = var.ami_id
  instance_type          = var.instance_type_master
  subnet_id              = count.index == 0 ? aws_subnet.private_1a.id : aws_subnet.private_1b.id
  vpc_security_group_ids = [aws_security_group.elasticsearch.id]

  tags = {
    Name        = "${var.project}-${var.environment}-master-${count.index}"
    Role        = "master"
    Environment = var.environment
    Project     = var.project
  }
}

# ── Ingest nodes (Logstash + ES data/ingest role) ────────────────────────────

resource "aws_instance" "ingest" {
  count = 2

  ami                    = var.ami_id
  instance_type          = var.instance_type_ingest
  subnet_id              = count.index == 0 ? aws_subnet.private_1a.id : aws_subnet.private_1b.id
  vpc_security_group_ids = [aws_security_group.elasticsearch.id, aws_security_group.ingest.id]

  tags = {
    Name        = "${var.project}-${var.environment}-ingest-${count.index}"
    Role        = "ingest"
    Environment = var.environment
    Project     = var.project
  }
}

# ── Data nodes (ES data role, large EBS volumes) ─────────────────────────────

resource "aws_instance" "data" {
  count = 3

  ami                    = var.ami_id
  instance_type          = var.instance_type_data
  subnet_id              = count.index % 2 == 0 ? aws_subnet.private_1a.id : aws_subnet.private_1b.id
  vpc_security_group_ids = [aws_security_group.elasticsearch.id]

  tags = {
    Name        = "${var.project}-${var.environment}-data-${count.index}"
    Role        = "data"
    Environment = var.environment
    Project     = var.project
  }
}

# ── Kibana ────────────────────────────────────────────────────────────────────

resource "aws_instance" "kibana" {
  ami                    = var.ami_id
  instance_type          = var.instance_type_kibana
  subnet_id              = aws_subnet.private_1a.id
  vpc_security_group_ids = [aws_security_group.elasticsearch.id, aws_security_group.kibana.id]

  tags = {
    Name        = "${var.project}-${var.environment}-kibana"
    Role        = "kibana"
    Environment = var.environment
    Project     = var.project
  }
}
