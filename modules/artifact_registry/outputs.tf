output "repo_url" {
  description = "URL del Artifact Registry"
  # Formato: REGION-docker.pkg.dev/PROJECT_ID/REPO_NAME
  value = "${var.region}-docker.pkg.dev/${var.project_id}/${var.repository_id}"
}