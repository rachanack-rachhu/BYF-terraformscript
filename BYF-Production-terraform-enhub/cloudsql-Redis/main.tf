
# Cloud SQL Instance

resource "google_sql_database_instance" "default" {
  name                 = var.instance_id
  region               = var.region
  deletion_protection  = true
  database_version     = "MYSQL_8_0_40"

  settings {
    tier              = "db-custom-2-8192"
    availability_type = "REGIONAL"
    disk_size         = 20
    disk_type         = "PD_SSD"
    activation_policy = "ALWAYS"

    backup_configuration {
      enabled            = true
      binary_log_enabled = true
      start_time         = "03:00"
    }

    ip_configuration {
      ipv4_enabled    = false
      private_network = var.private_network
    }
  }
}

resource "google_sql_user" "default" {
  name     = var.db_user
  instance = google_sql_database_instance.default.name
  password = var.db_password
}


# Redis Instance

resource "google_redis_instance" "primary" {
  name               = var.redis_instance_id
  tier               = var.tier
  memory_size_gb     = var.capacity
  region             = var.region
  authorized_network = var.network
  connect_mode       = "PRIVATE_SERVICE_ACCESS"
  transit_encryption_mode = "SERVER_AUTHENTICATION"
}
