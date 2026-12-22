terraform {
    backend "s3" {
        bucket = "infratfstate"
        key = "infratfstate/priv-deployment/terraform.tfstate"
        profile = "hetzner"
        region = "us-east-1"

        endpoints = {
            s3 = "https://fsn1.your-objectstorage.com"
        }
        skip_credentials_validation = true
        skip_region_validation      = true
        skip_metadata_api_check     = true
        skip_requesting_account_id  = true

        use_path_style = true
        
    }
}