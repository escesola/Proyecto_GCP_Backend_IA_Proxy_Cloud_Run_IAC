# 1. Service Account para Cloud Run (Jira Proxy)
resource "google_service_account" "proxy_sa" {
  account_id   = "${var.cloudrun_name}-sa"
  display_name = "Service Account for Jira Proxy"
  project      = var.project_id
}

# 2. Servicio de Cloud Run
resource "google_cloud_run_v2_service" "default" {
  name     = var.cloudrun_name
  location = var.location
  ingress  = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false #Protección contra borrado deshabilitado

  template {
    # --- Asignar la Service Account ---
    service_account = google_service_account.proxy_sa.email

    vpc_access {
      connector = var.connector_id # Permitir el acceso al VPC connector
      egress    = "ALL_TRAFFIC"
    }

    containers {
      image = var.docker_image
      
      # Secreto 1: Jira Key
      env {
        name = "JIRA_PROXY_SECRET"
        value_source {
          secret_key_ref {
            secret  = var.jira_secret_name
            version = "latest"
          }
        }
      }

      # Secreto 2: Client Secret
      env {
        name = "CLIENT_SECRET"
        value_source {
          secret_key_ref {
            secret  = var.oauth_secret_name
            version = "latest"
          }
        }
      }

      # URL del LB interno (AI Backend)
      env {
        name  = "AI_BACKEND_INTERNAL_URL"
        value = "http://${var.backend_lb_ip}"
      }

      # Variables OAuth
      env {
        name  = "CLIENT_ID"
        value = var.oauth_client_id
      }
      env {
        name  = "OAUTH_TOKEN_URL"
        value = var.oauth_token_url
      }
    }
  }
  
  # Dependencia explícita para que primero se cree la service account
  depends_on = [google_service_account.proxy_sa]
}

# Permitir acceso público a Cloud Run ya que el propio cloud run hará de proxy para dejar pasar al backend de IA
resource "google_cloud_run_service_iam_member" "public_access" {
  service  = google_cloud_run_v2_service.default.name
  location = google_cloud_run_v2_service.default.location
  project  = var.project_id
  
  role     = "roles/run.invoker"
  member   = "allUsers"
}