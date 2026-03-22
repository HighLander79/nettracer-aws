output "nlb_dns_name" {
  description = "NLB endpoint — ISP operators send NetFlow/IPFIX here"
  value       = aws_lb.ingest.dns_name
}

output "kibana_url" {
  description = "Kibana URL via ALB"
  value       = "https://${aws_lb.kibana.dns_name}"
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "master_node_ips" {
  description = "Private IPs of Elasticsearch master nodes"
  value       = aws_instance.master[*].private_ip
}

output "ingest_node_ips" {
  description = "Private IPs of ingest nodes (Logstash + ES)"
  value       = aws_instance.ingest[*].private_ip
}

output "data_node_ips" {
  description = "Private IPs of Elasticsearch data nodes"
  value       = aws_instance.data[*].private_ip
}
