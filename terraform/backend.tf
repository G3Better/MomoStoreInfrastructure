terraform {
  backend "s3" {
    bucket = "trashfts-tf-state-bucket"
    key    = "k8s/terraform.tfstate"
    region = "ru-central1"

    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }

    skip_region_validation      = true
    skip_credentials_validation = true
    skip_requesting_account_id  = true
  }
}
