# Variables generales
variable "project_id" {
  type    = string
  default = "osoto-mcds-2410"
}

variable "region" {
  type    = string
  default = "europe-west1"
}

variable "location" {
  type    = string
  default = "europe-west1"
}

# Variable para el artifact Registry
variable "repository_id" {
  type = string
  default = "osoto-artifact-registry"
}

# Networking
variable "vpc_name" {
  type = string
  default = "immune-vpc" 
  }

variable "subnet_name" {
  type = string
  default = "immune-subnet" 
  }
variable "subnet_cidr" {
  type = string
  default = "10.0.1.0/24" 
  }
variable "connector_name" {
  type = string
  default = "run-vpc-conn" 
  }

variable "connector_cidr" {
  type = string
  default = "10.8.0.0/28" 
  }

# Cloud Run

variable "image_tag" {
  description = "Tag de la imagen a desplegar (ej: v1.0.0, latest, o un hash)"
  type        = string
  default     = "latest" # Valor por defecto para despliegues iniciales
}

variable "image_name" {
  description = "Nombre de la imagen dentro del repositorio"
  default     = "jira-proxy-app"
}

variable "cr_service_name" {
  description = "El nombre que tendrá el servicio Cloud Run en Google Cloud"
  type        = string
  default     = "jira-auth-proxy"
}

# Variables para IAM
variable "oauth_client_id" {
  description = "El Client ID o Email de la Service Account que identifica al Proxy ante el sistema de destino"
  type = string
  default = "jira-auth-proxy-sa@osoto-mcds-2410.iam.gserviceaccount.com"
}

variable "oauth_token_url" {
  description = "URL del endpoint del proveedor de identidad donde se solicita el token de acceso"
  type = string
  default = "https://httpbin.org/post"
}