###############################################################################
# Core identity
###############################################################################

variable "project_id" {
  description = "GCP project ID where the GKE sandbox cluster lives."
  type        = string
}

variable "region" {
  description = "GCP region for the GKE cluster and its node pools."
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the new GKE sandbox cluster."
  type        = string
  default     = "sandbox-cluster"
}

###############################################################################
# Networking — references to existing infrastructure
###############################################################################

variable "network_name" {
  description = "Name of the existing VPC network the cluster is deployed into."
  type        = string
}

variable "subnet_name" {
  description = "Name of the existing subnetwork in the target region."
  type        = string
}

variable "ip_range_pods" {
  description = "Name of the secondary IP range on the subnet used for pod IPs."
  type        = string
}

variable "ip_range_services" {
  description = "Name of the secondary IP range on the subnet used for service ClusterIPs."
  type        = string
}

###############################################################################
# Private cluster
###############################################################################

variable "master_ipv4_cidr_block" {
  description = "/28 CIDR block reserved for the GKE master plane VPC peering. Must not overlap with pre-environment (172.16.0.0/28) or any other existing ranges."
  type        = string
  default     = "172.16.0.16/28"
}

variable "master_authorized_networks" {
  description = "List of CIDR blocks permitted to reach the cluster master endpoint. Empty list = no restriction (sandbox default)."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}

###############################################################################
# IAM
###############################################################################

variable "node_service_account" {
  description = "The account_id (short form, not email) of the service account attached to GKE nodes. Must be created before first apply — see prerequisites in main.tf."
  type        = string
  default     = "sandbox-cluster-node-sa"
}

###############################################################################
# On-demand node pool
###############################################################################

variable "ondemand_machine_type" {
  description = "Compute Engine machine type for the on-demand node pool. GPU pools require N1 family; entry-level GPU = n1-standard-4."
  type        = string
  default     = "n1-standard-4"
}

variable "ondemand_min_count" {
  description = "Minimum number of nodes per zone for the on-demand pool (autoscaling lower bound). Set equal to max_count to disable autoscaling."
  type        = number
  default     = 1
}

variable "ondemand_max_count" {
  description = "Maximum number of nodes per zone for the on-demand pool (autoscaling upper bound). With node_zones = 2 zones, 1/zone = 2 nodes total."
  type        = number
  default     = 1
}

variable "node_zones" {
  description = "Explicit list of zones for the node pool. Limit to 2 zones to achieve exactly 2 nodes total (1 per zone) when min/max_count = 1."
  type        = list(string)
  default     = ["us-central1-a", "us-central1-b"]
}

###############################################################################
# GPU accelerator (T4 — entry-level)
###############################################################################

variable "gpu_type" {
  description = "NVIDIA GPU accelerator type attached to each node. nvidia-tesla-t4 is the lowest-cost discrete GPU on GCP."
  type        = string
  default     = "nvidia-tesla-t4"
}

variable "gpu_count" {
  description = "Number of GPU accelerators per node."
  type        = number
  default     = 1
}
