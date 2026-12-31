variable "github_repo" { default = "Sibichakkaravarthi7/production-cicd-pipeline" }
resource "google_project_service" "services" {
  for_each           = toset(["compute", "container", "iam", "iamcredentials", "sts", "artifactregistry"])
  service            = "${each.key}.googleapis.com"
  disable_on_destroy = false
}
resource "google_compute_network" "vpc" {
  name                    = "release-network"
  auto_create_subnetworks = false
  depends_on              = [google_project_service.services]
}
resource "google_compute_subnetwork" "cluster" {
  name          = "release-subnet"
  network       = google_compute_network.vpc.id
  ip_cidr_range = "10.12.0.0/20"
  secondary_ip_range {
    range_name    = "pods"
    ip_cidr_range = "10.16.0.0/16"
  }
  secondary_ip_range {
    range_name    = "services"
    ip_cidr_range = "10.17.0.0/20"
  }
}
resource "google_artifact_registry_repository" "images" {
  repository_id = "releases"
  format        = "DOCKER"
  location      = var.region
  depends_on    = [google_project_service.services]
}
resource "google_service_account" "nodes" {
  account_id = "release-nodes"
  depends_on = [google_project_service.services]
}
resource "google_project_iam_member" "node_role" {
  project = var.project
  role    = "roles/container.defaultNodeServiceAccount"
  member  = "serviceAccount:${google_service_account.nodes.email}"
}
resource "google_artifact_registry_repository_iam_member" "pull" {
  location   = var.region
  repository = google_artifact_registry_repository.images.name
  role       = "roles/artifactregistry.reader"
  member     = "serviceAccount:${google_service_account.nodes.email}"
}
resource "google_container_cluster" "cluster" {
  name                = "release-lab"
  location            = var.region
  enable_autopilot    = true
  deletion_protection = false
  network             = google_compute_network.vpc.id
  subnetwork          = google_compute_subnetwork.cluster.id
  ip_allocation_policy {
    cluster_secondary_range_name  = "pods"
    services_secondary_range_name = "services"
  }
  cluster_autoscaling {
    auto_provisioning_defaults {
      service_account = google_service_account.nodes.email
    }
  }
  depends_on = [google_project_iam_member.node_role, google_artifact_registry_repository_iam_member.pull]
}
resource "google_service_account" "delivery" {
  account_id = "release-workflow"
  depends_on = [google_project_service.services]
}
resource "google_iam_workload_identity_pool" "github" {
  workload_identity_pool_id = "release-github"
  depends_on                = [google_project_service.services]
}
resource "google_iam_workload_identity_pool_provider" "github" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.github.workload_identity_pool_id
  workload_identity_pool_provider_id = "main-branch"
  attribute_mapping = {
    "google.subject"       = "assertion.sub"
    "attribute.repository" = "assertion.repository"
  }
  attribute_condition = "assertion.repository == '${var.github_repo}' && assertion.ref == 'refs/heads/main' && assertion.sub == 'repo:${var.github_repo}:environment:production'"
  oidc { issuer_uri = "https://token.actions.githubusercontent.com" }
}
resource "google_service_account_iam_member" "github" {
  service_account_id = google_service_account.delivery.name
  role               = "roles/iam.workloadIdentityUser"
  member             = "principalSet://iam.googleapis.com/${google_iam_workload_identity_pool.github.name}/attribute.repository/${var.github_repo}"
}
resource "google_artifact_registry_repository_iam_member" "push" {
  repository = google_artifact_registry_repository.images.name
  location   = var.region
  role       = "roles/artifactregistry.writer"
  member     = "serviceAccount:${google_service_account.delivery.email}"
}
resource "google_project_iam_member" "discover" {
  project = var.project
  role    = "roles/container.clusterViewer"
  member  = "serviceAccount:${google_service_account.delivery.email}"
}
output "identity_provider" { value = google_iam_workload_identity_pool_provider.github.name }
output "delivery_account" { value = google_service_account.delivery.email }
output "cluster" { value = google_container_cluster.cluster.name }
output "region" { value = var.region }
