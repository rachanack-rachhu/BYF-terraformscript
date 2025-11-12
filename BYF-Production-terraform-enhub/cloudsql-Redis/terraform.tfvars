project_id        = "your-project-id"
region            = "us-central1"
private_network   = "projects/mythic-beanbag-463309-e9/global/networks/your-vpc-name"

# Cloud SQL
instance_id       = "your-instance-name"
db_password       = "your-password"

# Redis
redis_instance_id = "redis-instance-name"
tier              = "STANDARD_HA"
capacity          = 5
network           = "projects/mythic-beanbag-463309-e9/global/networks/your-vpc-name"
