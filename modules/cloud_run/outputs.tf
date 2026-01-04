# 3. OUTPUT (Necesario para el módulo IAM) para poder asignar el rol correspondiente a la SA
output "proxy_sa_email" {
  value = google_service_account.proxy_sa.email
}