resource "google_compute_network" "vpc" {
  name                    = var.vpc_name
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "subnet" {
  name          = var.subnet_name
  ip_cidr_range = var.subnet_cidr
  region        = var.region
  network       = google_compute_network.vpc.id
}

# Crea el puente de red necesario para que servicios Serverless (como Cloud Run)
# puedan comunicarse con recursos de IP privada (como el Balanceador Interno) en la VPC.
resource "google_vpc_access_connector" "connector" {
  name          = var.connector_name
  region        = var.region
  ip_cidr_range = var.connector_cidr
  network       = google_compute_network.vpc.name
  machine_type  = "e2-micro"
  min_instances = 2
  max_instances = 3
}

# Permitir el tráfico por el puerto 80 en la Red
resource "google_compute_firewall" "allow_connector" {
  name    = "${var.vpc_name}-allow-connector"
  network = google_compute_network.vpc.name
  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
  source_ranges = [var.connector_cidr]
}

# Regla para que el Balanceador sepa si las VMs están vivas
resource "google_compute_firewall" "allow_health_check" {
  name    = "${var.vpc_name}-allow-health-check"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }
  source_ranges = ["130.211.0.0/22", "35.191.0.0/16"]
  target_tags   = ["allow-health-check"]
}

# Permite conectar por SSH desde la consola de Google (Botón SSH)
resource "google_compute_firewall" "allow_iap_ssh" {
  name    = "${var.vpc_name}-allow-iap-ssh"
  network = google_compute_network.vpc.name

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  # Rango OBLIGATORIO de Google para el servicio IAP
  source_ranges = ["35.235.240.0/20"]
}