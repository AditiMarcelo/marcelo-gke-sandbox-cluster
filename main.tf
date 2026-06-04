###############################################################################
# Provider configuration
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
    prefix = "marcelo-sandbox"
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

###############################################################################
# Data sources — reference existing networking infrastructure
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

###############################################################################
# GKE cluster — using the official Google kubernetes-engine module
# https://registry.terraform.io/modules/terraform-google-modules/kubernetes-engine/google/latest
###############################################################################

module "gke" {
  source  = "terraform-google-modules/kubernetes-engine/google"
  version = "44.2.0"

  # ── Identity ──────────────────────────────────────────────────────────────
  project_id = var.project_id
  name       = var.cluster_name
  region     = var.region

  # ── Networking ────────────────────────────────────────────────────────────
  network    = data.google_compute_network.vpc.name
  subnetwork = data.google_compute_subnetwork.subnet.name

  # No pre-configured secondary ranges on the default subnet — let GKE
  # auto-provision alias IP ranges for pods and services.
  ip_range_pods     = ""
  ip_range_services = ""

  # ── Release channel ───────────────────────────────────────────────────────
  # REGULAR channel tracks the latest stable Kubernetes release.
  release_channel    = "REGULAR"
  kubernetes_version = "latest"

  # ── Lifecycle ─────────────────────────────────────────────────────────────
  # Remove the default node pool immediately after cluster creation so that
  # the separately managed node pool below owns the full lifecycle.
  remove_default_node_pool = true

  # ── Service account ───────────────────────────────────────────────────────
  # Use the existing least-privilege node SA; do not let the module create a new one.
  create_service_account = false
  service_account        = data.google_service_account.gke_nodes.email

  # ── Sandbox defaults ──────────────────────────────────────────────────────
  deletion_protection = false # Allow terraform destroy in sandbox environments

  # ── Node pools ────────────────────────────────────────────────────────────
  node_pools = [
    {
      name               = "sandbox-pool"
      machine_type       = var.machine_type
      node_count         = var.node_count
      min_count          = var.node_count # Fixed size — autoscaling disabled
      max_count          = var.node_count
      autoscaling        = false
      auto_repair        = true
      auto_upgrade       = true
      service_account    = data.google_service_account.gke_nodes.email
      disk_size_gb       = 50
      disk_type          = "pd-standard"
      image_type         = "COS_CONTAINERD"
      enable_secure_boot = true
    }
  ]

  node_pools_oauth_scopes = {
    all = [
      "https://www.googleapis.com/auth/logging.write",
      "https://www.googleapis.com/auth/monitoring",
      "https://www.googleapis.com/auth/devstorage.read_only",
    ]
  }

  node_pools_labels = {
    all = {}
    sandbox-pool = {
      env = "sandbox"
    }
  }

  node_pools_metadata = {
    all = {
      disable-legacy-endpoints = "true"
    }
  }
}
