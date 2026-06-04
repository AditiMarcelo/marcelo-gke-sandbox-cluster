###############################################################################
# Core identity
###############################################################################

variable "project_id" {
  description = "GCP project ID where the GKE cluster will be created."
  type        = string
}

variable "region" {
  description = "GCP region for the GKE cluster and its node pool."
  type        = string
  default     = "us-central1"
}

variable "cluster_name" {
  description = "Name of the GKE cluster."
  type        = string
  default     = "marcelo-sandbox"
}

###############################################################################
# Networking (references to existing infrastructure)
###############################################################################

variable "network_name" {
  description = "Name of the existing VPC network to deploy the cluster into."
  type        = string
}

variable "subnet_name" {
  description = "Name of the existing subnetwork in the target region."
  type        = string
}

###############################################################################
# Node pool
###############################################################################

variable "machine_type" {
  description = "Compute Engine machine type for cluster nodes."
  type        = string
  default     = "e2-standard-2"
}

variable "node_count" {
  description = "Fixed number of nodes in the node pool (autoscaling is disabled)."
  type        = number
  default     = 3
}

variable "node_service_account" {
  description = "The account_id (short form, not email) of the existing service account to attach to GKE nodes."
  type        = string
}
