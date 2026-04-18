resource "google_service_account" "default" {
  account_id   = "compute-sa"
  display_name = "Default Compute Service Account"
}

resource "google_compute_instance_template" "tpl" {
  name         = "app-template"
  machine_type = "e2-medium"

  disk {
    source_image = "debian-cloud/debian-11"
    auto_delete  = true
    boot         = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.subnet.id
  }

  metadata_startup_script = file("./scripts/startup.sh")

  service_account {
    email  = google_service_account.default.email
    scopes = ["cloud-platform"]
  }
}

resource "google_compute_health_check" "hc" {
  name = "http-health-check"
  http_health_check {
    port = 80
  }
}

resource "google_compute_instance_group_manager" "mig" {
  name               = "app-mig"
  base_instance_name = "app"
  target_size        = 2
  version {
    instance_template = google_compute_instance_template.tpl.id
  }
  named_port {
    name = "http"
    port = 80
  }
}

resource "google_compute_autoscaler" "autoscaler" {
  name   = "app-autoscaler"
  target = google_compute_instance_group_manager.mig.id
  autoscaling_policy {
    max_replicas    = 5
    min_replicas    = 1
    cpu_utilization {
      target = 0.6
    }
  }
}