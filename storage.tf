resource "google_storage_bucket" "bucket" {
  name          = "${var.project_id}-media-storage"
  location      = "EU"
  force_destroy = true
}