terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

provider "google" {
  credentials = file("/Users/dileepthiruvenkadam/Documents/HHN/Winter Semester 2024/Cloud Computing/cc-terraform/cc-terraform-447310-ebd654bfc739.json")
  project     = "cc-terraform-447310"
  region      = "europe-west3"
}
