resource "google_artifact_registry_repository" "artifact" {
  location      = var.location
  repository_id = var.repository_id
  description   = "Artifact registry for Docker Images"
  format        = "DOCKER"
}

