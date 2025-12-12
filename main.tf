
# Create the bucket to store the static site files
resource "google_storage_bucket" "static_site" {
  name          = "cc-terraform-bucket1"
  location      = "europe-west3"
  storage_class = "STANDARD"

  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }

  uniform_bucket_level_access = true

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [name]
  }
}

# Grant public access to the bucket
resource "google_storage_bucket_iam_binding" "public" {
  bucket = google_storage_bucket.static_site.name
  role   = "roles/storage.objectViewer"
  members = [
    "allUsers"
  ]
}

# Upload the generated index.html file to the bucket
resource "local_file" "website_index" {
  content = templatefile("${path.module}/index.html.tftpl", {
    api_url_v2 = google_cloud_run_v2_service.api_service_v2.uri
  })
  filename = "${path.module}/index.html"
}

resource "google_storage_bucket_object" "index_html" {
  name         = "index.html"
  bucket       = google_storage_bucket.static_site.name
  source       = local_file.website_index.filename
  content_type = "text/html"
}

# Cloud Run service for custom JSON response
resource "google_cloud_run_v2_service" "api_service" {
  name     = "api-service"
  location = "europe-west3"
  ingress  = "INGRESS_TRAFFIC_ALL"

  template {
    containers {
      image = "hashicorp/http-echo"
      args = [
        "-text", "{\"message\": \"This is my custom JSON response!\"}",
        "-listen", ":8080",
      ]
      ports {
        container_port = 8080
      }
    }
  }
}

# Cloud Run service for another custom message
resource "google_cloud_run_v2_service" "api_service_v2" {
  name     = "api-service-v2"
  location = "europe-west3"
  ingress  = "INGRESS_TRAFFIC_ALL"
  template {
    containers {
      image = "hashicorp/http-echo"
      args = [
        "-text", "{\"message\": \"Hello Cloud!\"}",
        "-listen", ":8080",
        "-headers", "Access-Control-Allow-Origin:*",
        "-headers", "Access-Control-Allow-Methods:GET",
        "-headers", "Access-Control-Allow-Headers:Content-Type",
        "-headers", "Content-Type:application/json"
      ]
      ports {
        container_port = 8080
      }
    }
  }
}

# IAM binding to allow public access to Cloud Run services
resource "google_cloud_run_v2_service_iam_binding" "allow_all_users" {
  name     = google_cloud_run_v2_service.api_service.name
  location = google_cloud_run_v2_service.api_service.location
  role     = "roles/run.invoker"
  members  = [
    "allUsers"
  ]
}

# Null resource to set request timeout using gcloud CLI
resource "null_resource" "set_timeout" {
  provisioner "local-exec" {
    command = "gcloud run services update api-service-v2 --region=europe-west3 --timeout=20s"
  }

  depends_on = [google_cloud_run_v2_service.api_service_v2]
}
resource "google_cloud_run_v2_service_iam_binding" "allow_all_users_v2" {
  name     = google_cloud_run_v2_service.api_service_v2.name
  location = google_cloud_run_v2_service.api_service_v2.location
  role     = "roles/run.invoker"
  members  = [
    "allUsers"
  ]
}

# Output the Cloud Run service URLs
output "service_url" {
  value = google_cloud_run_v2_service.api_service.uri
}

output "service_url_v2" {
  value = google_cloud_run_v2_service.api_service_v2.uri
}

output "bucket_url" {
  value = google_storage_bucket.static_site.url
}
