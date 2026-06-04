###############################################################################
# Cluster identity
###############################################################################

output "cluster_name" {
  description = "Name of the GKE cluster."
  value       = module.gke.name
}

output "cluster_id" {
  description = "Fully-qualified cluster ID (projects/PROJECT/locations/REGION/clusters/NAME)."
  value       = module.gke.cluster_id
}

output "region" {
  description = "GCP region the cluster is deployed in."
  value       = module.gke.region
}

###############################################################################
# Connectivity
###############################################################################

output "cluster_endpoint" {
  description = "Public endpoint of the GKE cluster API server."
  value       = module.gke.endpoint
  sensitive   = true # Treat as sensitive — access is controlled by IAM + network policy
}

output "cluster_ca_certificate" {
  description = "Base64-encoded public certificate of the cluster's certificate authority."
  value       = module.gke.ca_certificate
  sensitive   = true
}

output "kubeconfig_command" {
  description = "Run this command to configure kubectl access to the cluster."
  value       = "gcloud container clusters get-credentials ${module.gke.name} --region ${module.gke.region} --project ${var.project_id}"
}
