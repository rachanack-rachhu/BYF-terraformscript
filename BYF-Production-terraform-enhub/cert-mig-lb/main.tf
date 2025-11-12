
# --- Global IP Address ---
resource "google_compute_global_address" "default" {
  name    = var.global_ip_name
  project = var.project_id
}


# --- Dummy managed SSL cert (so HTTPS proxy can be created immediately) ---
resource "google_compute_managed_ssl_certificate" "dummy_cert" {
  name    = "ssl-dummy-${var.domain_name_sanitized}"
  project = var.project_id


  managed {
    domains = ["dummy.${var.domain_name}"]
  }
}


# --- Certificate Manager: DNS auth, Managed wildcard certificate, certificate map & entries ---
resource "google_certificate_manager_dns_authorization" "dns_auth" {
  name    = "dns-authz-${var.domain_name_sanitized}"
  domain  = var.domain_name
  project = var.project_id
}


resource "google_certificate_manager_certificate" "wildcard_cert" {
  name    = "cert-${var.domain_name_sanitized}"
  project = var.project_id


  managed {
    domains            = ["*.${var.domain_name}", var.domain_name]
    dns_authorizations = [google_certificate_manager_dns_authorization.dns_auth.id]
  }
}


resource "google_certificate_manager_certificate_map" "cert_map" {
  name    = "cert-map-${var.domain_name_sanitized}"
  project = var.project_id
}


resource "google_certificate_manager_certificate_map_entry" "wildcard_entry" {
  name         = "cert-map-entry-wildcard"
  map          = google_certificate_manager_certificate_map.cert_map.name
  project      = var.project_id
  hostname     = "*.${var.domain_name}"
  certificates = [google_certificate_manager_certificate.wildcard_cert.id]


  depends_on = [
    google_certificate_manager_certificate.wildcard_cert,
    google_certificate_manager_certificate_map.cert_map
  ]
}


resource "google_certificate_manager_certificate_map_entry" "root_entry" {
  name         = "cert-map-entry-root"
  map          = google_certificate_manager_certificate_map.cert_map.name
  project      = var.project_id
  hostname     = var.domain_name
  certificates = [google_certificate_manager_certificate.wildcard_cert.id]


  depends_on = [
    google_certificate_manager_certificate.wildcard_cert,
    google_certificate_manager_certificate_map.cert_map
  ]
}




# -------------------------
# DEFAULT CLOUD ARMOR POLICY
# -------------------------

resource "google_compute_security_policy" "default_policy" {
  name    = "default-cloud-armor-policy"
  project = var.project_id


  description = "Default Cloud Armor policy for all LB backends"


  rule {
    action   = "allow"
    priority = 1000
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
    description = "Allow all traffic by default"
  }


  # Default deny rule (lowest priority)
  rule {
    action   = "deny(403)"
    priority = 2147483647
    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = []
      }
    }
    description = "Deny everything else"
  }
}


# -------------------------
# INSTANCE TEMPLATES & MIGs
# -------------------------


# Website
resource "google_compute_instance_template" "website_template" {
  name_prefix  = var.website_template_prefix
  project      = var.project_id
  region       = var.region
  machine_type = "e2-medium"
  tags         = ["http-server", "https-server", "lb-health-check"]


  disk {
    source_image = var.website_image
    auto_delete  = true
    boot         = true
  }


  network_interface {
    network    = "projects/${var.project_id}/global/networks/${var.vpc_name}"
    subnetwork = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
    access_config {}
  }


  service_account {
    email  = var.service_account
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }


  lifecycle { create_before_destroy = true }
}


resource "google_compute_instance_group_manager" "website_mig" {
  name               = var.website_mig_name
  base_instance_name = "website"
  zone               = var.zone
  project            = var.project_id
  target_size        = 1


  version {
    instance_template = google_compute_instance_template.website_template.id
  }


  named_port {
    name = "http"
    port = 81
  }
}


resource "google_compute_autoscaler" "website_asg" {
  name    = var.website_asg_name
  zone    = var.zone
  project = var.project_id
  target  = google_compute_instance_group_manager.website_mig.id


  autoscaling_policy {
    min_replicas = 1
    max_replicas = 2
    cpu_utilization { target = 0.6 }
  }
}


resource "google_compute_health_check" "website_hc" {
  name    = var.website_hc_name
  project = var.project_id


  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2


  http_health_check {
    port         = 81
    request_path = "/"
  }
}


resource "google_compute_backend_service" "website_backend" {
  name                  = var.website_backend_svc_name
  project               = var.project_id
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  load_balancing_scheme = "EXTERNAL_MANAGED"
  enable_cdn            = true


  backend {
    group            = google_compute_instance_group_manager.website_mig.instance_group
    balancing_mode   = "UTILIZATION"
    max_utilization  = 0.8
    capacity_scaler  = 1.0
  }


  health_checks = [google_compute_health_check.website_hc.id]
  security_policy    = google_compute_security_policy.default_policy.id




  log_config {
    enable      = true
    sample_rate = 1.0
  }
}


# Frontend
resource "google_compute_instance_template" "frontend_template" {
  name_prefix  = var.frontend_template_prefix
  project      = var.project_id
  region       = var.region
  machine_type = "e2-medium"
  tags         = ["http-server", "https-server", "lb-health-check"]


  disk {
    source_image = var.frontend_image
    auto_delete  = true
    boot         = true
  }


  network_interface {
    network    = "projects/${var.project_id}/global/networks/${var.vpc_name}"
    subnetwork = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
    access_config {}
  }


  service_account {
    email  = var.service_account
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }


  lifecycle { create_before_destroy = true }
}


resource "google_compute_instance_group_manager" "frontend_mig" {
  name               = var.frontend_mig_name
  base_instance_name = "frontend"
  zone               = var.zone
  project            = var.project_id
  target_size        = 1


  version {
    instance_template = google_compute_instance_template.frontend_template.id
  }


  named_port {
    name = "http"
    port = 80
  }
}


resource "google_compute_autoscaler" "frontend_asg" {
  name    = var.frontend_asg_name
  zone    = var.zone
  project = var.project_id
  target  = google_compute_instance_group_manager.frontend_mig.id


  autoscaling_policy {
    min_replicas = 1
    max_replicas = 2
    cpu_utilization { target = 0.6 }
  }
}


resource "google_compute_health_check" "frontend_hc" {
  name    = var.frontend_hc_name
  project = var.project_id


  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2


  http_health_check {
    port         = 80
    request_path = "/"
  }
}


resource "google_compute_backend_service" "frontend_backend" {
  name                  = var.frontend_backend_svc_name
  project               = var.project_id
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  load_balancing_scheme = "EXTERNAL_MANAGED"
  enable_cdn            = true


  backend {
    group            = google_compute_instance_group_manager.frontend_mig.instance_group
    balancing_mode   = "UTILIZATION"
    max_utilization  = 0.8
    capacity_scaler  = 1.0
  }


  health_checks = [google_compute_health_check.frontend_hc.id]
  security_policy    = google_compute_security_policy.default_policy.id



  log_config {
    enable      = true
    sample_rate = 1.0
  }
}


# Backend
resource "google_compute_instance_template" "backend_template" {
  name_prefix  = var.backend_template_prefix
  project      = var.project_id
  region       = var.region
  machine_type = "n2-standard-2"
  tags         = ["http-server", "https-server", "lb-health-check"]


  disk {
    source_image = var.backend_image
    auto_delete  = true
    boot         = true
  }


  network_interface {
    network    = "projects/${var.project_id}/global/networks/${var.vpc_name}"
    subnetwork = "projects/${var.project_id}/regions/${var.region}/subnetworks/${var.subnet_name}"
    access_config {}
  }


  service_account {
    email  = var.service_account
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }


  lifecycle { create_before_destroy = true }
}


resource "google_compute_instance_group_manager" "backend_mig" {
  name               = var.backend_mig_name
  base_instance_name = "backend"
  zone               = var.zone
  project            = var.project_id
  target_size        = 1


  version {
    instance_template = google_compute_instance_template.backend_template.id
  }


  named_port {
    name = "http"
    port = 80
  }
}


resource "google_compute_autoscaler" "backend_asg" {
  name    = var.backend_asg_name
  zone    = var.zone
  project = var.project_id
  target  = google_compute_instance_group_manager.backend_mig.id


  autoscaling_policy {
    min_replicas = 2
    max_replicas = 3
    cpu_utilization { target = 0.6 }
  }
}


resource "google_compute_health_check" "backend_hc" {
  name    = var.backend_hc_name
  project = var.project_id


  check_interval_sec  = 5
  timeout_sec         = 5
  healthy_threshold   = 2
  unhealthy_threshold = 2


  http_health_check {
    port         = 80
    request_path = "/health"
  }
}


resource "google_compute_backend_service" "backend_backend" {
  name                  = var.backend_backend_svc_name
  project               = var.project_id
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  load_balancing_scheme = "EXTERNAL_MANAGED"
  enable_cdn            = true


  backend {
    group            = google_compute_instance_group_manager.backend_mig.instance_group
    balancing_mode   = "UTILIZATION"
    max_utilization  = 0.8
    capacity_scaler  = 1.0
  }


  health_checks = [google_compute_health_check.backend_hc.id]
security_policy    = google_compute_security_policy.default_policy.id




  log_config {
    enable      = true
    sample_rate = 1.0
  }
}


# -------------------------
# URL MAP and Proxies
# -------------------------
resource "google_compute_url_map" "default" {
  name            = var.url_map_name
  project         = var.project_id
  default_service = google_compute_backend_service.website_backend.id


  host_rule {
    hosts        = var.website_hosts
    path_matcher = "website-matcher"
  }


  host_rule {
    hosts        = var.backend_hosts
    path_matcher = "backend-matcher"
  }


  host_rule {
    hosts        = var.frontend_hosts
    path_matcher = "frontend-matcher"
  }


  # dev-wp.bigyellowfish.io, dev-web.bigyellowfish.io → website backend
  path_matcher {
    name            = "website-matcher"
    default_service = google_compute_backend_service.website_backend.id
  }


  # dev-ws.bigyellowfish.io → backend backend
  path_matcher {
    name            = "backend-matcher"
    default_service = google_compute_backend_service.backend_backend.id


    path_rule {
      paths   = ["/api/*"]
      service = google_compute_backend_service.backend_backend.id
    }
  }


  # dev.bigyellowfish.io → frontend backend
  path_matcher {
    name            = "frontend-matcher"
    default_service = google_compute_backend_service.frontend_backend.id
  }
}


# HTTP → HTTPS Redirect
resource "google_compute_url_map" "redirect" {
  name    = "${var.url_map_name}-redirect"
  project = var.project_id


  default_url_redirect {
    https_redirect         = true
    strip_query            = false
    redirect_response_code = "MOVED_PERMANENTLY_DEFAULT"
  }
}


resource "google_compute_target_http_proxy" "redirect" {
  name    = var.http_redirect_proxy_name
  project = var.project_id
  url_map = google_compute_url_map.redirect.id
}


resource "google_compute_global_forwarding_rule" "http" {
  name                  = "http-forwarding-rule"
  project               = var.project_id
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "80"
  target                = google_compute_target_http_proxy.redirect.id
  ip_address            = google_compute_global_address.default.address
}


# HTTPS proxy with dummy + cert map
resource "google_compute_target_https_proxy" "default" {
  name    = var.https_proxy_name
  project = var.project_id
  url_map = google_compute_url_map.default.id


  ssl_certificates = [
    google_compute_managed_ssl_certificate.dummy_cert.self_link
  ]


  certificate_map = "//certificatemanager.googleapis.com/projects/${var.project_id}/locations/global/certificateMaps/${google_certificate_manager_certificate_map.cert_map.name}"


  depends_on = [
    google_compute_managed_ssl_certificate.dummy_cert,
    google_certificate_manager_certificate_map.cert_map
  ]
}


resource "google_compute_global_forwarding_rule" "https" {
  name                  = "https-forwarding-rule"
  project               = var.project_id
  ip_protocol           = "TCP"
  load_balancing_scheme = "EXTERNAL_MANAGED"
  port_range            = "443"
  target                = google_compute_target_https_proxy.default.id
  ip_address            = google_compute_global_address.default.address
}



