# 1. Secreto para la API Key de Jira
resource "google_secret_manager_secret" "jira_secret" {
  secret_id = "jira-proxy-shared-key"
  replication {
    auto {}
  }
}

# Versión inicial "dummy" (GCP exige tener al menos una versión)
resource "google_secret_manager_secret_version" "jira_secret_v1" {
  secret      = google_secret_manager_secret.jira_secret.id
  secret_data = "cambiame_en_consola_jira_secret"
}

# 2. Secreto para el OAuth Client Secret
resource "google_secret_manager_secret" "oauth_secret" {
  secret_id = "oauth-client-secret"
  replication {
    auto {}
  }
}

# Valor del secreto de oauth (GCP exige tener al menos una versión)
resource "google_secret_manager_secret_version" "oauth_secret_v1" {
  secret      = google_secret_manager_secret.oauth_secret.id
  secret_data = "cambiame_en_consola_client_secret"
}