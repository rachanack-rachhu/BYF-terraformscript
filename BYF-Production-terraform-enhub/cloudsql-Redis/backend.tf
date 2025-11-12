terraform {
  backend "gcs" {
    bucket = "your-tfstate-bucket-name"        #Replace with your GCS bucket name
    prefix = "your-folder-name/terraform.tfstate" #  Folder path for state file
  }
}


