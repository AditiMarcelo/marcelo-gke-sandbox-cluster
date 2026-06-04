###############################################################################
# GKE pre-environment cluster — private cluster using the private-cluster submodule
#
# This configuration manages the EXISTING prod-cluster (pre-environment tier).
# Run `terraform apply` with the import blocks in import.tf to adopt the live
# cluster into state without recreating it.
#
# Module docs:
# https://registry.terraform.io/modules/terraform-google-modules/kubernetes-engine/google/latest/submodules/private-cluster
###############################################################################

module "gke" {
  source  = "terraform-google-modules/kubernetes-engine/google//modules/private-cluster"
  version = "44.2.0"

  # ── Identity ──────────────────────────────────────────────────────────────
  project_id = var.project_id
  name       = var.cluster_name
  region     = var.region

  # ── Networking ────────────────────────────────────────────────────────────
  network    = data.google_compute_network.vpc.name
  subnetwork = data.google_compute_subnetwork.subnet.name

  # Named secondary ranges provisioned on prod-cluster-subnet
  ip_range_pods     = var.ip_range_pods
  ip_range_services = var.ip_range_services

  # ── Private cluster ───────────────────────────────────────────────────────
  enable_private_nodes    = true
  enable_private_endpoint = false                    # public endpoint kept for CI/admin access
  master_ipv4_cidr_block  = var.master_ipv4_cidr_block

  # Authorized networks — restricts who may reach the public master endpoint
  master_authorized_networks = var.master_authorized_networks

  # ── Release channel ───────────────────────────────────────────────────────
  release_channel    = "REGULAR"
  kubernetes_version = "latest"

  # ── Security ──────────────────────────────────────────────────────────────
  enable_shielded_nodes = true

  # Workload Identity — "enabled" auto-sets the pool to [project_id].svc.id.goog
  identity_namespace = "enabled"

  # Node metadata mode: GKE_METADATA activates the Workload Identity metadata server
  node_metadata = "GKE_METADATA"

  # ── Addons ────────────────────────────────────────────────────────────────
  dns_cache                  = true
  gce_pd_csi_driver          = true
  horizontal_pod_autoscaling = true
  http_load_balancing        = true

  # ── Observability ─────────────────────────────────────────────────────────
  logging_service    = "logging.googleapis.com/kubernetes"
  monitoring_service = "monitoring.googleapis.com/kubernetes"

  # ── Service account ───────────────────────────────────────────────────────
  create_service_account = false
  service_account        = data.google_service_account.gke_nodes.email

  # ── Lifecycle ─────────────────────────────────────────────────────────────
  remove_default_node_pool = true
  deletion_protection      = false # Set true before promoting to a real production workload

  # ── Node pools ────────────────────────────────────────────────────────────
  node_pools = [
    # On-demand pool — runs critical / non-preemptible workloads
    {
      name            = "ondemand-critical-pool"
      machine_type    = var.ondemand_machine_type
      min_count       = var.ondemand_min_count
      max_count       = var.ondemand_max_count
      autoscaling     = true
      location_policy = "BALANCED"
      auto_repair     = true
      auto_upgrade    = true
      service_account = data.google_service_account.gke_nodes.email
      disk_size_gb    = 50
      disk_type       = "pd-balanced"
      image_type      = "COS_CONTAINERD"
      spot            = false

      # Shielded instance config — integrity monitoring on, secure boot off
      # (matches live cluster: enable_secure_boot not set, enableIntegrityMonitoring: true)
      enable_integrity_monitoring = true
      enable_secure_boot          = false
    },

    # Spot pool — cheaper capacity for fault-tolerant / batch workloads
    {
      name            = "spot-workload-pool"
      machine_type    = var.spot_machine_type
      min_count       = var.spot_min_count
      max_count       = var.spot_max_count
      autoscaling     = true
      location_policy = "BALANCED"
      auto_repair     = true
      auto_upgrade    = true
      service_account = data.google_service_account.gke_nodes.email
      disk_size_gb    = 50
      disk_type       = "pd-balanced"
      image_type      = "COS_CONTAINERD"
      spot            = true

      enable_integrity_monitoring = true
      enable_secure_boot          = false
    },
  ]

  # ── OAuth scopes ──────────────────────────────────────────────────────────
  # cloud-platform scope gives the node SA access to all APIs it has IAM for;
  # this matches the live cluster (single scope, not granular scopes).
  node_pools_oauth_scopes = {
    all = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  # ── Labels ────────────────────────────────────────────────────────────────
  node_pools_labels = {
    all = {}
    ondemand-critical-pool = {
      env  = "pre-environment"
      pool = "ondemand-critical"
    }
    spot-workload-pool = {
      env  = "pre-environment"
      pool = "spot"
    }
  }

  # ── Metadata ──────────────────────────────────────────────────────────────
  node_pools_metadata = {
    all = {
      disable-legacy-endpoints = "true"
    }
  }

  # ── Taints ────────────────────────────────────────────────────────────────
  # Spot nodes are tainted so only pods that tolerate interruption land here.
  node_pools_taints = {
    all = []
    spot-workload-pool = [
      {
        key    = "cloud.google.com/gke-spot"
        value  = "true"
        effect = "NO_SCHEDULE"
      }
    ]
  }
}
