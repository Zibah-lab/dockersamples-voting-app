# Enable Compute Engine and Kubernetes Engine APIs idempotently without disabling on destroy
resource "google_project_service" "compute" {
  service            = "compute.googleapis.com"
  disable_on_destroy = false
}

resource "google_project_service" "container" {
  service            = "container.googleapis.com"
  disable_on_destroy = false
  depends_on         = [google_project_service.compute]
}

# Reference the default VPC required by the capstone rubric
data "google_compute_network" "default" {
  name       = var.network
  depends_on = [google_project_service.compute]
}

# Provision a zonal GKE cluster in the default VPC with a custom-managed node pool
resource "google_container_cluster" "primary" {
  name     = var.cluster_name
  location = var.zone
  network  = data.google_compute_network.default.name

  # Remove the default node pool immediately so node configuration is managed explicitly
  remove_default_node_pool = true
  initial_node_count       = 1

  deletion_protection = var.deletion_protection

  release_channel {
    channel = "REGULAR"
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  resource_labels = {
    managed_by = "terraform"
    project    = "voting-app"
    env        = var.environment
  }

  depends_on = [google_project_service.container]
}

resource "google_container_node_pool" "primary_nodes" {
  name       = "${var.cluster_name}-pool"
  location   = var.zone
  cluster    = google_container_cluster.primary.name
  node_count = var.node_count

  node_config {
    machine_type = var.machine_type
    disk_type    = "pd-standard"
    disk_size_gb = var.disk_size_gb

    oauth_scopes = [
      "https://www.googleapis.com/auth/cloud-platform",
    ]

    labels = {
      env = var.environment
      app = "voting-app"
    }

    tags = ["voting-app-node"]

    metadata = {
      disable-legacy-endpoints = "true"
    }
  }
}
