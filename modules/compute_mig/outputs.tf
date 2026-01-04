# Esta variable de tipo output la emplearemos para pasarsela al LB para que pueda conectar los backends (el MIG)
output "instance_group" {
  description = "Self-link del grupo de instancias gestionado"
  value       = google_compute_region_instance_group_manager.mig.instance_group
}