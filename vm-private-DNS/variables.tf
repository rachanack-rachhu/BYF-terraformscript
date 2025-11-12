variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "Region for resources"
  type        = string
}

variable "zone" {
  description = "Zone for VM"
  type        = string
}

variable "zone_name" {
  description = "Private DNS zone name"
  type        = string
}

variable "dns_name" {
  description = "DNS domain name"
  type        = string
}

variable "vpc_name" {
  description = "VPC network name"
  type        = string
}

variable "subnet_name" {
  description = "Subnet name for VM"
  type        = string
}

variable "record_name" {
  description = "A record name for DNS"
  type        = string
}

variable "instance_name" {
  description = "VM instance name"
  type        = string
}

variable "machine_type" {
  description = "VM machine type"
  type        = string
}

variable "custom_image_name" {
  description = "Custom image name for VM boot disk"
  type        = string
}

variable "service_account_email" {
  description = "Service account email for VM"
  type        = string
}
