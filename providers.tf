###############################################################################
# Terraform version constraints and backend
###############################################################################

terraform {
  required_version = ">= 1.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.0"
    }
  }

  backend "gcs" {
    bucket = "cloud-practice-sandbox-tfstate"
    prefix = "pre-environment/prod-cluster"
  }
}

###############################################################################
# Provider
###############################################################################

provider "google" {
  project = var.project_id
  region  = var.region
}
