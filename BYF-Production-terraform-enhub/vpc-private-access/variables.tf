# -----------------------------
# Project and Region Variables
# -----------------------------
variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "Region for resources"
  type        = string
}

# -----------------------------
# Network Configuration
# -----------------------------
variable "vpc_name" {
  description = "VPC Name"
  type        = string
}

variable "subnet_name" {
  description = "Subnet Name"
  type        = string
}

variable "subnet_ip_range" {
  description = "Subnet CIDR Range"
  type        = string
}

# -----------------------------
# Firewall Rule Names
# -----------------------------
variable "allow_custom_role" {
  description = "Firewall rule name for allow-custom"
  type        = string
}

variable "allow_icmp_role" {
  description = "Firewall rule name for allow-icmp"
  type        = string
}

variable "allow_rdp_role" {
  description = "Firewall rule name for allow-rdp"
  type        = string
}

variable "allow_ssh_role" {
  description = "Firewall rule name for allow-ssh"
  type        = string
}



variable "allow_tcp_role" {
  description = "Firewall rule name for allow-tcp-8080"
  type        = string
}

variable "allow_all_role" {
  description = "Firewall rule name for allow-all-egress"
  type        = string
}

variable "allow_ing_role" {
  description = "Firewall rule name for deny-all-ingress"
  type        = string
}

# -----------------------------
# Private Service Access
# -----------------------------
variable "private_access" {
  description = "Reserved private IP range for service networking (e.g., Cloud SQL)"
  type        = string
}
