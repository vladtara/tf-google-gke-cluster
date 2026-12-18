variable "GOOGLE_PROJECT" {
  type        = string
  description = "GCP project name"
}

variable "GOOGLE_REGION" {
  type        = string
  default     = "us-central1"
  description = "GCP region to use"
}

variable "GKE_MACHINE_TYPE" {
  type        = string
  default     = "e2-standard-2"
  description = "Machine type"
}

variable "GKE_NUM_NODES" {
  type        = number
  default     = 2
  description = "GKE nodes number"
}

variable "GKE_CLUSTER_NAME" {
  type        = string
  default     = "main"
  description = "GKE cluster name"
}

variable "GKE_POOL_NAME" {
  type        = string
  default     = "main"
  description = "GKE pool name"
}

variable "GOOGLE_ZONE" {
  type        = string
  default     = "us-central1-c"
  description = "GKE zone within GOOGLE_REGION"
}

variable "GKE_DELETION_PROTECTION" {
  type        = bool
  description = "Prevent Terraform from deleting the cluster. Disable explicitly for disposable labs."
  default     = true
  nullable    = false
}
