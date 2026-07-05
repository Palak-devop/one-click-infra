variable "aws_region" {
  type        = string
  description = "AWS region to deploy resources"
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR block for the VPC"
  default     = "10.0.0.0/16"
}

variable "public_subnet_1_cidr" {
  type        = string
  description = "CIDR block for Public Subnet 1"
  default     = "10.0.1.0/24"
}

variable "public_subnet_2_cidr" {
  type        = string
  description = "CIDR block for Public Subnet 2"
  default     = "10.0.2.0/24"
}

variable "private_subnet_1_cidr" {
  type        = string
  description = "CIDR block for Private Subnet 1"
  default     = "10.0.3.0/24"
}

variable "private_subnet_2_cidr" {
  type        = string
  description = "CIDR block for Private Subnet 2"
  default     = "10.0.4.0/24"
}

variable "bastion_instance_type" {
  type        = string
  description = "Instance type for the Bastion Host"
  default     = "t3.micro"
}

variable "app_instance_type" {
  type        = string
  description = "Instance type for the App Servers (Grafana + VM)"
  default     = "t3.small"
}

variable "backup_bucket_prefix" {
  type        = string
  description = "Prefix for the S3 bucket used for backups"
  default     = "demo-vm-backups"
}
