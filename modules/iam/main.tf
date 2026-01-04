# modules/iam/main.tf

# Permiso para leer secreto JIRA
resource "google_secret_manager_secret_iam_member" "jira_secret_access" {
  secret_id = var.jira_secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.proxy_sa_email}"
}

# Permiso para leer secreto OAUTH
resource "google_secret_manager_secret_iam_member" "oauth_secret_access" {
  secret_id = var.oauth_secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${var.proxy_sa_email}"
}
