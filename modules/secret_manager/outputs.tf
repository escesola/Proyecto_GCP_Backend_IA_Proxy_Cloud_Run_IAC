# Nombres cortos (para Cloud Run)
output "jira_secret_name" {
  value = google_secret_manager_secret.jira_secret.secret_id
}

output "oauth_secret_name" {
  value = google_secret_manager_secret.oauth_secret.secret_id
}

# IDs completos (para IAM - permisos)
output "jira_secret_id" {
  value = google_secret_manager_secret.jira_secret.id
}

output "oauth_secret_id" {
  value = google_secret_manager_secret.oauth_secret.id
}