# Reserve a static internal IP address
resource "google_compute_address" "internal_ip" {
  name         = "${var.instance_name}-internal-ip"
  address_type = "INTERNAL"
  purpose      = "GCE_ENDPOINT"
  subnetwork   = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
  region       = var.region
}

# Create VM instance with reserved internal IP and ephemeral external IP
resource "google_compute_instance" "vm_instance" {
  name         = var.instance_name
  machine_type = var.machine_type
  zone         = var.zone

  # Boot disk from your custom image
  boot_disk {
    initialize_params {
      image = "projects/${var.project_id}/global/images/${var.custom_image_name}"
    }
  }

  # Network interface — use reserved internal IP, and allocate ephemeral external IP
  network_interface {
    subnetwork = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
    network_ip = google_compute_address.internal_ip.address

    # Ephemeral external IP (automatically assigned)
    access_config {}
  }

  # Attach service account for Cloud API access
  service_account {
    email  = var.service_account_email
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  metadata = {
    enable-oslogin = "TRUE"
  }
}

# Create a private DNS zone for internal resolution
resource "google_dns_managed_zone" "private_zone" {
  name        = var.zone_name
  dns_name    = "${var.dns_name}."
  description = "Private DNS zone for internal resources"
  visibility  = "private"

  private_visibility_config {
    networks {
      network_url = "projects/${var.project_id}/global/networks/${var.vpc_name}"
    }
  }
}

# Create an A record that maps the DNS name to the reserved internal IP
resource "google_dns_record_set" "a_record" {
  name         = "${var.record_name}."
  type         = "A"
  ttl          = 300
  managed_zone = google_dns_managed_zone.private_zone.name
  rrdatas      = [google_compute_address.internal_ip.address]

  depends_on = [google_compute_instance.vm_instance]
}
