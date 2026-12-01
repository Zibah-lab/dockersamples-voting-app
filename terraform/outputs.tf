output "cluster_name" {
  description = "Name of the provisioned GKE cluster"
  value       = google_container_cluster.primary.name
}

output "cluster_location" {
  description = "Zone where the GKE cluster is running"
  value       = google_container_cluster.primary.location
}

output "cluster_endpoint" {
  description = "Control plane endpoint IP for the GKE cluster"
  value       = google_container_cluster.primary.endpoint
}

output "kubeconfig_command" {
  description = "CLI command to configure kubectl for this GKE cluster"
  value       = "gcloud container clusters get-credentials ${google_container_cluster.primary.name} --zone ${google_container_cluster.primary.location} --project ${var.project_id}"
}
