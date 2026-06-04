###############################################################################
# Import blocks — adopt existing GCP resources into Terraform state
#
# These blocks tell Terraform to import the live prod-cluster resources on the
# FIRST `terraform apply` instead of creating new ones.
#
# After the initial import succeeds and all resources appear in `terraform show`
# with no planned changes, you may remove this file (the resources will remain
# in state). Keeping it is also safe — Terraform no-ops on already-imported IDs.
#
# Reference IDs were captured from live GCP on 2026-06-04.
###############################################################################

# ── GKE cluster ───────────────────────────────────────────────────────────────
# The private-cluster module manages a google_container_cluster resource.
# Terraform resource address: module.gke.google_container_cluster.primary
import {
  to = module.gke.google_container_cluster.primary
  id = "projects/cloud-practice-sandbox/locations/us-central1/clusters/prod-cluster"
}

# ── Node pools ────────────────────────────────────────────────────────────────
# Each pool is managed as google_container_node_pool.pools["<name>"]
import {
  to = module.gke.google_container_node_pool.pools["ondemand-critical-pool"]
  id = "projects/cloud-practice-sandbox/locations/us-central1/clusters/prod-cluster/nodePools/ondemand-critical-pool"
}

import {
  to = module.gke.google_container_node_pool.pools["spot-workload-pool"]
  id = "projects/cloud-practice-sandbox/locations/us-central1/clusters/prod-cluster/nodePools/spot-workload-pool"
}
