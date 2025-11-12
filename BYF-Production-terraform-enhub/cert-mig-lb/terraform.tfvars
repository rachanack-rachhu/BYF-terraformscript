# project & location
project_id = "your-project-id"
region     = "asia-southeast1"
zone       = "asia-southeast1-a"

# domain
domain_name           = "your-domain"
domain_name_sanitized = "your-domain"     # <= no dots, lowercase, hyphens only

# network
vpc_name    = "byf-dev"
subnet_name = "singapore-subnet"

# service account (make sure your user has iam.serviceAccountUser on this SA)
service_account = "613125347481-compute@developer.gserviceaccount.com"



# --- Instance Images ---
website_image  = "projects/your-project/global/images/your-website-image"
frontend_image = "projects/your-project/global/images/your-frontend-image"
backend_image  = "projects/your-project/global/images/your-backend-image"

# resource naming
global_ip_name              = "gcp-lb-ip-address"
website_template_prefix     = "website-template-"
website_mig_name            = "website-mig"
website_asg_name            = "website-asg"
website_hc_name             = "website-hc"
website_backend_svc_name    = "website-backend-svc"
frontend_template_prefix    = "frontend-template-"
frontend_mig_name           = "frontend-mig"
frontend_asg_name           = "frontend-asg"
frontend_hc_name            = "frontend-hc"
frontend_backend_svc_name   = "frontend-backend-svc"
backend_template_prefix     = "backend-template-"
backend_mig_name            = "backend-mig"
backend_asg_name            = "backend-asg"
backend_hc_name             = "backend-hc"
backend_backend_svc_name    = "backend-backend-svc"
url_map_name                = "main-url-map"
http_redirect_proxy_name    = "http-redirect-proxy"
https_proxy_name            = "https-proxy"

# host rules
website_hosts  = ["dev-wp.bigyellowfish.io", "dev-web.bigyellowfish.io"]
frontend_hosts = ["dev.bigyellowfish.io"]
backend_hosts  = ["dev-ws.bigyellowfish.io"]
