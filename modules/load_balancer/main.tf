# Health check que comprobará el estado del backend sobre el puerto 80
resource "google_compute_health_check" "hc" {
  name = "internal-hc"
  http_health_check {
    port = 80
  }
}

# Recurso de balanceador de carga, se encarga de mandar las peticiones al grupo de instancias que tenemos configurado (el MIG). Se encarga de asignar el Heath check configurado previamente y define el tipo de táfico
# Público o privado en nuestro caso privado (internal)
resource "google_compute_region_backend_service" "backend" {
  name                  = "internal-backend-svc"
  region                = var.region
  health_checks         = [google_compute_health_check.hc.id]
  load_balancing_scheme = "INTERNAL"

  backend {
    group = var.instance_group_url
    balancing_mode = "CONNECTION"
  }
}

# Direción a la que Cloud enviará las peticiones en caso de que se autentique correctamente.
resource "google_compute_forwarding_rule" "frontend" {
  name                  = "internal-lb-frontend"
  region                = var.region
  load_balancing_scheme = "INTERNAL"
  backend_service       = google_compute_region_backend_service.backend.id
  ports                 = ["80"]
  network               = var.network_name
  subnetwork            = var.subnet_name
}