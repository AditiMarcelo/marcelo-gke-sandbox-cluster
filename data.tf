###############################################################################
# Data sources — reference existing networking and IAM infrastructure
###############################################################################

data "google_compute_network" "vpc" {
  name    = var.network_name
  project = var.project_id
}

data "google_compute_subnetwork" "subnet" {
  name    = var.subnet_name
  region  = var.region
  project = var.project_id
}

data "google_service_account" "gke_nodes" {
  account_id = var.node_service_account
  project    = var.project_id
}
