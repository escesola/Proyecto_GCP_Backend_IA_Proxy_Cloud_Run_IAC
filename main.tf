# module "networking" {
#   source = "./modules/networking"

#   project_id     = var.project_id
#   region         = var.region
#   vpc_name       = var.vpc_name
#   subnet_name    = var.subnet_name
#   subnet_cidr    = var.subnet_cidr
#   connector_name = var.connector_name
#   connector_cidr = var.connector_cidr
# }
# module "secret_manager" {
#   source     = "./modules/secret_manager"
#   project_id = var.project_id
# }
# module "artifact_registry" {
#   source        = "./modules/artifact_registry"
#   repository_id = var.repository_id
#   location      = var.location
#   project_id    = var.project_id
#   region        = var.region

# }

# module "compute_mig" {
#   source = "./modules/compute_mig"
#   region               = var.region
#   instance_name_prefix = "ai-backend"
#   machine_type         = "e2-medium"     # Ajusta según necesidad de IA
#   image_type           = "debian-cloud/debian-11" # O tu imagen con la IA preinstalada
  
#   # Conexión con Networking (Usamos los outputs del módulo networking)
#   network_name         = module.networking.network_name
#   subnet_name          = module.networking.subnet_name
  
#   # Script de inicio (Instalar dependencias de IA, levantar servidor FastAPI, etc.)
#   startup_script_content = <<-EOF
#     #! /bin/bash
#     set -e
    
#     # 1. Instalar Nginx
#     apt-get update
#     apt-get install -y nginx

#     # 2. Asegurar que el servicio está activo
#     systemctl enable nginx
#     systemctl start nginx

#     # 3. Sobrescribir la página de inicio para saber que somos nosotros
#     echo '{"status": "ok", "server": "nginx", "message": "Backend VIVO"}' > /var/www/html/index.html
#   EOF
# }

# module "load_balancer" {
#   source = "./modules/load_balancer" # Asegúrate de que la carpeta se llama así
#   region     = var.region
  
#   # --- CORRECCIÓN 1: Nombres de variables de red ---
#   # El módulo pide 'network_name', no 'network'
#   network_name = module.networking.network_name
  
#   # El módulo pide 'subnet_name', no 'subnetwork'
#   subnet_name  = module.networking.subnet_name

#   # --- CORRECCIÓN 2: Conexión con el MIG ---
#   # El módulo no usa un bloque 'backends', pide una variable simple 'instance_group_url'
#   instance_group_url = module.compute_mig.instance_group
  
#   # Nota: He quitado la variable 'name' porque en el código de tu módulo 
#   # los nombres están "hardcoded" (fijos) como "internal-backend-svc", 
#   # así que pasarle un nombre aquí no haría nada o daría error si no está declarado en variables.tf.
# }

# module "cloud_run" {
#   source = "./modules/cloud_run"

#   project_id      = var.project_id
#   location        = var.location
#   cloudrun_name   = var.cr_service_name
  
#   # Construimos la URL de la imagen AQUÍ, fuera del módulo
#   docker_image    = "${var.location}-docker.pkg.dev/${var.project_id}/${var.repository_id}/${var.image_name}:${var.image_tag}"

#   # VPC Access
#   connector_id    = module.networking.connector_id

#   # --- SECRETOS ---
#   jira_secret_name  = module.secret_manager.jira_secret_name
#   oauth_secret_name = module.secret_manager.oauth_secret_name

#   # --- CONFIGURACIÓN BACKEND ---
#   # Terraform pasará la IP del Load Balancer a la variable correcta
#   backend_lb_ip     = module.load_balancer.lb_ip 

#   # --- CONFIGURACIÓN OAUTH ---
#   oauth_client_id = var.oauth_client_id
#   oauth_token_url = var.oauth_token_url

#   # Dependencias
#   depends_on = [module.secret_manager, module.load_balancer, module.networking]
# }

# module "iam" {
#   source          = "./modules/iam"
#   project_id      = var.project_id
#   proxy_sa_email  = module.cloud_run.proxy_sa_email
  
#   # IDs de secretos para permisos
#   jira_secret_id  = module.secret_manager.jira_secret_id
#   oauth_secret_id = module.secret_manager.oauth_secret_id
# }