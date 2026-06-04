###############################################################################
# Core identity
###############################################################################

variable "project_id" {
  description = "GCP project ID where the GKE cluster lives."
  type        = string
}

variable "region" {
  description = "GCP region for the GKE cluster and its node pools."
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the existing GKE cluster (pre-environment tier)."
  type        = string
  default     = "prod-cluster"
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
  description = "/28 CIDR block reserved for the GKE master plane VPC peering. Must not overlap with any existing ranges."
  type        = string
  default     = "172.16.0.0/28"
}

variable "master_authorized_networks" {
  description = "List of CIDR blocks permitted to reach the cluster master endpoint."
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
  description = "The account_id (short form, not email) of the existing service account attached to GKE nodes."
  type        = string
}

###############################################################################
# On-demand node pool
###############################################################################

variable "ondemand_machine_type" {
  description = "Compute Engine machine type for the on-demand node pool."
  type        = string
  default     = "e2-standard-2"
}

variable "ondemand_min_count" {
  description = "Minimum number of nodes per zone for the on-demand pool (autoscaling lower bound)."
  type        = number
  default     = 1
}

variable "ondemand_max_count" {
  description = "Maximum number of nodes per zone for the on-demand pool (autoscaling upper bound)."
  type        = number
  default     = 3
}

###############################################################################
# Spot node pool
###############################################################################

variable "spot_machine_type" {
  description = "Compute Engine machine type for the spot node pool."
  type        = string
  default     = "e2-standard-4"
}

variable "spot_min_count" {
  description = "Minimum number of nodes per zone for the spot pool (autoscaling lower bound)."
  type        = number
  default     = 1
}

variable "spot_max_count" {
  description = "Maximum number of nodes per zone for the spot pool (autoscaling upper bound)."
  type        = number
  default     = 4
}
