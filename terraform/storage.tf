# EBS gp3 data volumes for Elasticsearch data nodes
# Equivalent to the dedicated data disks on on-prem hardware

resource "aws_ebs_volume" "data" {
  count = 3

  availability_zone = count.index % 2 == 0 ? "eu-west-1a" : "eu-west-1b"
  size              = var.data_volume_size_gb
  type              = "gp3"
  iops              = var.data_volume_iops
  encrypted         = true

  tags = {
    Name        = "${var.project}-${var.environment}-data-vol-${count.index}"
    Environment = var.environment
    Project     = var.project
  }
}

resource "aws_volume_attachment" "data" {
  count = 3

  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.data[count.index].id
  instance_id = aws_instance.data[count.index].id
}
