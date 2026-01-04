# Instance template, el tipo de máquina y configuraciones que tendrá el MIG
resource "google_compute_instance_template" "image_tmpl" {
  name_prefix             = "${var.instance_name_prefix}-image-tmpl"
  machine_type            = var.machine_type
  region                  = var.region
  metadata_startup_script = var.startup_script_content
  tags                    = ["allow-health-check"]

  disk {
    source_image = var.image_type
    auto_delete  = true
    boot         = true
  }

  network_interface {
    network     = var.network_name
    subnetwork  = var.subnet_name
    access_config {
      # Se asigna IP efimera automática
    }
  }
  lifecycle {
    create_before_destroy = true
  }

}

# El recurso del MIG 
resource "google_compute_region_instance_group_manager" "mig" {
  name                       = "${var.instance_name_prefix}-mig"
  base_instance_name         = var.instance_name_prefix
  region                     = var.region
  target_size                = 2  
  version {
    instance_template = google_compute_instance_template.image_tmpl.id
  }

  named_port {
    name = "http"
    port = 80
  }
}