variable "region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "prod"
}

variable "project" {
  description = "Project name"
  type        = string
  default     = "nettracer"
}

variable "ami_id" {
  description = "AMI ID (Amazon Linux 2023)"
  type        = string
  default     = "ami-0d64bb532e0502c46"
}

variable "instance_type_master" {
  description = "EC2 instance type for Elasticsearch master nodes"
  type        = string
  default     = "t3.medium"
}

variable "instance_type_ingest" {
  description = "EC2 instance type for Logstash + ES ingest/data nodes"
  type        = string
  default     = "c5.2xlarge"
}

variable "instance_type_data" {
  description = "EC2 instance type for Elasticsearch data nodes"
  type        = string
  default     = "r5.2xlarge"
}

variable "instance_type_kibana" {
  description = "EC2 instance type for Kibana"
  type        = string
  default     = "t3.medium"
}

variable "data_volume_size_gb" {
  description = "EBS gp3 volume size in GB for data nodes"
  type        = number
  default     = 2000
}

variable "data_volume_iops" {
  description = "Provisioned IOPS for data node EBS volumes"
  type        = number
  default     = 6000
}
