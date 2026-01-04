variable "cloudrun_name" {
    type = string
}

variable "location" {
  type = string
}

variable "connector_id" {
  type = string
}

variable "backend_lb_ip" {
  type = string
}

variable "docker_image" {
  description = "URL completa de la imagen Docker a desplegar"
  type        = string
}

variable "jira_secret_name" {
  description = "Nombre del recurso en Secret Manager para la API Key de Jira"
  type        = string
}

variable "oauth_secret_name" {
  description = "Nombre del recurso en Secret Manager para el Client Secret"
  type        = string
}

variable "oauth_client_id" {
  description = "Client ID para OAuth 2.0 (Texto plano)"
  type        = string
}

variable "oauth_token_url" {
  description = "URL del endpoint de tokens (Texto plano)"
  type        = string
}

variable "project_id" {
  type = string
}