variable "project_id" {
  description = "GCP Project ID where the GKE cluster will be provisioned"
  type        = string
}

variable "region" {
  description = "GCP region for the provider"
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "GCP zone for the zonal GKE cluster (keeps node count exact and cost low)"
  type        = string
  default     = "us-central1-a"
}

variable "cluster_name" {
  description = "Name of the GKE Kubernetes cluster"
  type        = string
  default     = "voting-app-gke"
}

variable "network" {
  description = "VPC network name (uses the default VPC per capstone requirements)"
  type        = string
  default     = "default"
}

variable "machine_type" {
  description = "GCE machine type for GKE worker nodes (e2-medium is equivalent to t3.medium)"
  type        = string
  default     = "e2-medium"
}

variable "node_count" {
  description = "Number of worker nodes in the primary GKE node pool"
  type        = number
  default     = 2
}

variable "disk_size_gb" {
  description = "Boot disk size in GB per worker node"
  type        = number
  default     = 30
}

variable "deletion_protection" {
  description = "Set to false so terraform destroy can tear down the cluster cleanly during the capstone demo"
  type        = bool
  default     = false
}

variable "environment" {
  description = "Environment label applied to cluster resources"
  type        = string
  default     = "capstone"
}
