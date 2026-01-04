![Diagrama de la solución de Integración de servicio de IA en GCP ](API-IA.drawio.png)

## 1. Prerrequisitos en GCP

Antes de iniciar, es necesario configurar lo siguiente en la consola de Google Cloud:

1. **Bucket para Terraform State:**
* Crear un bucket para almacenar el estado (`.tfstate`).
* Ruta configurada: `terraform_tf_states/infraestructura/proyecto_backend_ia`.


2. **Service Account (SA):**
* Crear una Service Account dedicada para Terraform.
* **Permisos:** Asignar el rol de **Owner** (para evitar conflictos de permisos).
* **Key:** Generar y descargar la clave en formato `.json`.



## 2. Configuración en Azure DevOps

### 2.1. Configuración de la Service Account

1. Importar este repositorio en Azure DevOps.
2. Ir a **Pipelines** > **Library** > **Secure files**.
3. Subir el fichero `.json` descargado anteriormente (la clave de la SA).

### 2.2. Permisos del Pipeline

Es crucial autorizar el uso del fichero seguro en la pipeline:

1. Hacer clic en el fichero subido.
2. Ir a **Pipeline permissions**.
3. Autorizar la pipeline correspondiente (ej. `Master Cloud DevOps`).

### 2.3. Configuración del Pipeline YAML

* En el fichero `pipeline.yml`, modificar la variable `gcp_key_file` con el nombre exacto del **Secure File** que acabas de subir.
* **Nota:** Si es un proyecto nuevo, crear la pipeline desde *New Azure Pipeline* > *Azure Repos Git*.

## 3. Configuración de Terraform

En el fichero `variables.tf` ubicado en la raíz, actualizar las siguientes variables con los datos de tu entorno:

* `project_id`
* `repository_id`
* `oauth_client_id`

## 4. Fases de Despliegue

### Fase 1: Despliegue del Artifact Registry

Para poder construir las imágenes Docker, primero necesitamos el repositorio.

1. En el fichero `main.tf`, **comentar todos los recursos** excepto el módulo de `artifact_registry`.
2. Ejecutar la pipeline seleccionando la opción **Run Terraform Plan + Apply**.

### Fase 2: Configuración de Cloud Build (CI/CD)

Una vez creado el Artifact Registry, configuramos el trigger para construir la imagen de la aplicación.

1. Ir a **Google Cloud Console** > **Cloud Build** > **Triggers**.
2. Seleccionar región y **Conectar Repositorio**.
3. Elegir **GitHub (App de GitHub de Cloud Build)**.
4. Seleccionar el repositorio `cloudrun-demo` (contiene el Dockerfile y código fuente).
5. Crear un nuevo Trigger (`github-deploy-trigger-app`) con la siguiente configuración:
* **Configuración:** Archivo de configuración de Cloud Build.
* **Variables de sustitución:**
* `_IMAGE_NAME`: `jira-proxy-app`
* `_REGION`: `europe-west1`
* `_REPO_NAME`: `osoto-artifact-registry`
* `_SERVICE_NAME`: `jira-auth-proxy`




6. **Ejecutar el Trigger** manualmente para que se construya y suba la imagen al registro.

### Fase 3: Despliegue de la Infraestructura Completa

1. Volver al fichero `main.tf`.
2. **Descomentar** todos los recursos (Networking, Compute Engine, Load Balancer, Cloud Run, etc.).
3. Ejecutar de nuevo la pipeline en Azure DevOps con **Plan + Apply**.
4. Esperar a que finalice el despliegue.

## 5. Validación de la Solución

Una vez desplegado todo y verificado que el Balanceador de Carga y Cloud Run están activos, procedemos a la prueba de conectividad y seguridad.

### 5.1. Actualización del Secreto y Cloud Run

Ejecutar los siguientes comandos en **Cloud Shell** para establecer el secreto y forzar la actualización del servicio:

```bash
# 1. Crear nueva versión del secreto
echo -n "1234" | gcloud secrets versions add jira-proxy-shared-key --data-file=- --project=proyect_id

# 2. Forzar nueva revisión en Cloud Run para leer el secreto
gcloud run services update jira-auth-proxy \
  --region=europe-west1 \
  --update-env-vars FORCE_UPDATE=$(date +%s)

```

### 5.2. Prueba de Conectividad (CURL)

Realizar una petición al Proxy simulando ser Jira. Sustituye la URL por la de tu servicio Cloud Run:

```bash
curl -X POST "https://jira-auth-proxy-889096694562.europe-west1.run.app/webhook" \
  -H "Content-Type: application/json" \
  -H "X-Jira-Secret: 1234" \
  -d '{"ticket_id": "TEST-101", "summary": "Prueba de conectividad"}'

```

### 5.3. Resultado Esperado

Deberías recibir una respuesta JSON que confirma la autenticación y la respuesta del Backend (Nginx) a través de la red interna:

```json
{"proxy_status":"ok","backend_response":{"status":"ok","server":"nginx","message":"Backend VIVO"}}

```

Esto confirma que:

1. La autenticación con Secret Manager funciona.
2. Cloud Run accede al VPC Connector.
3. El tráfico atraviesa el Internal Load Balancer.
4. Llega a las VMs del Backend y Nginx responde.