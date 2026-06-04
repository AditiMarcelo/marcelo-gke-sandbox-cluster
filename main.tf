###############################################################################
# GKE sandbox-cluster — private cluster using the private-cluster submodule
#
# This configuration creates a NEW sandbox cluster in the same VPC as
# pre-environment (prod-cluster-vpc / prod-cluster-subnet). It is intentionally
# leaner: one spot node pool (GPU, ~67% cheaper than on-demand), smaller autoscaling range, and
# deletion_protection = false so it can be torn down freely.
#
# No import blocks — this is a net-new cluster; `terraform apply` creates it.
#
# Prerequisites before first apply:
#   1. Service account must exist:
#      gcloud iam service-accounts create sandbox-cluster-node-sa \
#        --project=cloud-practice-sandbox \
#        --display-name="GKE Sandbox Node SA"
#   2. Grant the SA the roles it needs (roles/logging.logWriter,
#      roles/monitoring.metricWriter, roles/monitoring.viewer,
#      roles/storage.objectViewer, roles/artifactregistry.reader).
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

  # Reuses the same named secondary ranges as pre-environment.
  # Both clusters can share these ranges as they each get IPs from the same
  # pools — GKE allocates non-overlapping blocks within the ranges.
  ip_range_pods     = var.ip_range_pods
  ip_range_services = var.ip_range_services

  # ── Private cluster ───────────────────────────────────────────────────────
  enable_private_nodes    = true
  enable_private_endpoint = false                    # public endpoint — fine for sandbox
  master_ipv4_cidr_block  = var.master_ipv4_cidr_block

  # No authorized network restrictions for sandbox; 0.0.0.0/0 is the default.
  master_authorized_networks = var.master_authorized_networks

  # ── Zone pinning ──────────────────────────────────────────────────────────
  # Restricts the cluster to exactly 2 zones so that 1 node/zone = 2 nodes total.
  # For a regional cluster, var.zones overrides the default (all zones in the region).
  zones = var.node_zones

  # ── Release channel ───────────────────────────────────────────────────────
  release_channel    = "REGULAR"
  kubernetes_version = "latest"

  # ── Security ──────────────────────────────────────────────────────────────
  enable_shielded_nodes = true

  # Workload Identity
  identity_namespace = "enabled"
  node_metadata      = "GKE_METADATA"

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
  deletion_protection      = false # sandbox — allow terraform destroy

  # ── Node pools ────────────────────────────────────────────────────────────
  node_pools = [
    # Spot pool with one T4 GPU per node.
    # 2 nodes total: 1 per zone, min = max = 1, autoscaling disabled.
    # GPU requires N1 machine family — n1-standard-4 (4 vCPU / 15 GB).
    # spot = true: GCP may preempt with ~30s notice; ~67% cheaper than on-demand.
    # Suitable for sandbox/batch workloads that tolerate interruption.
    {
      name               = "spot-pool"
      machine_type       = var.ondemand_machine_type
      min_count          = var.ondemand_min_count
      max_count          = var.ondemand_max_count
      autoscaling        = false   # fixed size — min == max == 1/zone
      location_policy    = "BALANCED"
      auto_repair        = true
      auto_upgrade       = true
      service_account    = data.google_service_account.gke_nodes.email
      disk_size_gb       = 50
      disk_type          = "pd-balanced"
      image_type         = "COS_CONTAINERD"
      spot               = true
      accelerator_count  = var.gpu_count
      accelerator_type   = var.gpu_type

      enable_integrity_monitoring = true
      enable_secure_boot          = false
    },
  ]

  # ── OAuth scopes ──────────────────────────────────────────────────────────
  node_pools_oauth_scopes = {
    all = ["https://www.googleapis.com/auth/cloud-platform"]
  }

  # ── Labels ────────────────────────────────────────────────────────────────
  node_pools_labels = {
    all = {}
    spot-pool = {
      env  = "sandbox"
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
  node_pools_taints = {
    all = []
  }
}
