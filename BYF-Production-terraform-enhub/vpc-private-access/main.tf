# --- Create VPC ---
resource "google_compute_network" "vpc_network" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

# --- Create Subnet ---
resource "google_compute_subnetwork" "subnet" {
  name                     = var.subnet_name
  ip_cidr_range            = var.subnet_ip_range
  region                   = var.region
  network                  = google_compute_network.vpc_network.id
  private_ip_google_access = true
}

# --- Enable the Service Networking API ---
resource "google_project_service" "service_networking" {
  project = var.project_id
  service = "servicenetworking.googleapis.com"
}

# --- Reserve a global internal IP range for VPC peering ---
resource "google_compute_global_address" "private_ip_alloc" {
  name          = var.private_access
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.vpc_network.id
}

# --- Create the Private Service Access (VPC Peering) connection ---
resource "google_service_networking_connection" "private_vpc_connection" {
  network                 = google_compute_network.vpc_network.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_ip_alloc.name]

  depends_on = [google_project_service.service_networking]
}

# --- Allow all traffic (custom rule) ---
resource "google_compute_firewall" "allow_custom" {
  name    = var.allow_custom_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "all"
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow all traffic from any source"
}

# --- Allow ICMP ---
resource "google_compute_firewall" "allow_icmp" {
  name    = var.allow_icmp_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "icmp"
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow ICMP traffic"
}

# --- Allow RDP ---
resource "google_compute_firewall" "allow_rdp" {
  name    = var.allow_rdp_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["3389"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow RDP access"
}

# --- Allow SSH ---
resource "google_compute_firewall" "allow_ssh" {
  name    = var.allow_ssh_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow SSH access"
}


# --- Allow TCP 8080 ---
resource "google_compute_firewall" "allow_tcp_8080" {
  name    = var.allow_tcp_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 8080"
}

# --- Allow TCP 81 ---
resource "google_compute_firewall" "allow_tcp_81" {
  name    = "allow-tcp-81"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["81"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 81"
}

# --- Allow TCP 3306 (MySQL) ---
resource "google_compute_firewall" "allow_tcp_3306" {
  name    = "allow-tcp-3306"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["3306"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 3306"
}

# --- Allow TCP 3001 ---
resource "google_compute_firewall" "allow_tcp_3001" {
  name    = "allow-tcp-3001"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["3001"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 3001"
}

# --- Allow TCP 6378 ---
resource "google_compute_firewall" "allow_tcp_6378" {
  name    = "allow-tcp-6378"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["6378"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 6378"
}

# --- Allow TCP 6606 ---
resource "google_compute_firewall" "allow_tcp_6606" {
  name    = "allow-tcp-6606"
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "tcp"
    ports    = ["6606"]
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow TCP traffic on port 6606"
}

# --- Allow all egress traffic ---
resource "google_compute_firewall" "allow_all_egress" {
  name    = var.allow_all_role
  network = google_compute_network.vpc_network.name

  allow {
    protocol = "all"
  }

  direction          = "EGRESS"
  destination_ranges = ["0.0.0.0/0"]
  description        = "Allow all egress traffic"
}

# --- Deny all other ingress traffic ---
resource "google_compute_firewall" "deny_all_ingress" {
  name    = var.allow_ing_role
  network = google_compute_network.vpc_network.name

  deny {
    protocol = "all"
  }

  direction     = "INGRESS"
  source_ranges = ["0.0.0.0/0"]
  description   = "Deny all other ingress traffic"
  priority      = 65535
}
