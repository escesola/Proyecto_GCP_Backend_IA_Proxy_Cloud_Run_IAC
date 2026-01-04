# IP del balanceador de carga que se pasará como variable de entorno a Cloud Run para que redirija todas las peticiones autenticadas al LB y el LB al Instance Group
output "lb_ip" {
    value = google_compute_forwarding_rule.frontend.ip_address 
}