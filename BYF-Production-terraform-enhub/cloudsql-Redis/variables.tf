# Shared Variables
variable "project_id" {
  description = "The ID of the GCP project."
  type        = string
}

variable "region" {
  description = "The GCP region."
  type        = string
}

variable "private_network" {
  description = "The VPC network for private IP."
  type        = string
}

# Cloud SQL Variables
variable "instance_id" {
  description = "The ID of the Cloud SQL instance."
  type        = string
}

variable "db_user" {
  description = "The username for the Cloud SQL database."
  type        = string
  default     = "root"
}

variable "db_password" {
  description = "The password for the Cloud SQL database."
  type        = string
  sensitive   = true
}

# Redis Variables
variable "redis_instance_id" {
  description = "The ID of the Redis instance"
  type        = string
}

variable "tier" {
  description = "Redis tier"
  type        = string
  default     = "STANDARD_HA"
}

variable "capacity" {
  description = "Redis memory size in GB"
  type        = number
}

variable "replica_count" {
  description = "Number of read replicas"
  type        = number
  default     = 1
}

variable "network" {
  description = "The self_link of the VPC network"
  type        = string
}
