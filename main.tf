# Configure the Google Cloud provider
provider "google" {
  # The GCP project to use
  project = var.GOOGLE_PROJECT
  # The GCP region to deploy resources in
  region = var.GOOGLE_REGION
  zone   = var.GOOGLE_ZONE
}

# Create the GKE (Google Kubernetes Engine) cluster
resource "google_container_cluster" "this" {
  deletion_protection = var.GKE_DELETION_PROTECTION

  # Name of the cluster
  name = var.GKE_CLUSTER_NAME
  # Zonal location for the cluster
  location = var.GOOGLE_ZONE

  # Explicitly drop the bootstrap pool so cost tools count only the managed pool.
  initial_node_count       = 1
  remove_default_node_pool = true

  # Workload Identity configuration for GKE
  workload_identity_config {
    workload_pool = "${var.GOOGLE_PROJECT}.svc.id.goog"
  }
}

# Create a custom node pool for the GKE cluster
resource "google_container_node_pool" "this" {
  # Name of the node pool
  name = var.GKE_POOL_NAME
  # GCP project to use (derived from the cluster)
  project = google_container_cluster.this.project
  # Attach node pool to the created cluster
  cluster = google_container_cluster.this.name
  # Zonal location
  location = google_container_cluster.this.location
  # Number of nodes in the pool
  node_count = var.GKE_NUM_NODES

  # Node configuration
  node_config {
    # Machine type for the nodes
    machine_type = var.GKE_MACHINE_TYPE
    disk_type    = "pd-balanced"
    disk_size_gb = 50
    workload_metadata_config {
      mode = "GKE_METADATA"
    }
  }
}

# Module to authenticate with GKE cluster using native Terraform module
module "gke_auth" {
  depends_on = [
    google_container_cluster.this
  ]
  # Source of the module (Terraform Registry)
  source  = "terraform-google-modules/kubernetes-engine/google//modules/auth"
  version = "47.2.0"
  # Project and cluster details for authentication
  project_id   = var.GOOGLE_PROJECT
  cluster_name = google_container_cluster.this.name
  location     = var.GOOGLE_ZONE
}

# Data source to retrieve the current Google client configuration
data "google_client_config" "current" {}

# Data source to fetch details about the created GKE cluster
data "google_container_cluster" "main" {
  # Name of the cluster
  name = google_container_cluster.this.name
  # Zonal location
  location = var.GOOGLE_ZONE
}
