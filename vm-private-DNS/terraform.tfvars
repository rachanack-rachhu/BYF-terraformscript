# Project and Region
project_id  = "your-project"
region      = "asia-southeast1"
zone        = "asia-southeast1-b"

# Networking
vpc_name    = "your-vpc"
subnet_name = "your-subnet"

# DNS Configuration
zone_name   = "internal-bigyellowfish"
dns_name    = "bigyellowfish.io"
record_name = "internal.bigyellowfish.io"

# VM Configuration
instance_name         = "internal-vm" #replace the vm name  
machine_type          = "e2-small"
custom_image_name     = "image-1" # Your custom image name
service_account_email = "compute-default service accout"#replace the compute-default service accout
