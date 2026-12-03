# __generated__ by Terraform
# Please review these resources and move them into your main configuration files.

# __generated__ by Terraform from "projects/mediclaim-509016/global/addresses/mediclaim-ingress-ip"
resource "google_compute_global_address" "ingress_ip" {
  lifecycle {
    prevent_destroy = true
  }

  address         = "136.82.164.21"
  address_type    = "EXTERNAL"
  deletion_policy = "DELETE"
  description     = null
  ip_version      = "IPV4"
  labels          = {}
  name            = "mediclaim-ingress-ip"
  network         = null
  prefix_length   = 0
  project         = "mediclaim-509016"
  purpose         = null
}

# __generated__ by Terraform from "mediclaim-claims-509016"
resource "google_storage_bucket" "claims" {
  lifecycle {
    prevent_destroy = true
  }

  default_event_based_hold    = false
  deletion_policy             = "DELETE"
  enable_object_retention     = false
  force_destroy               = false
  labels                      = {}
  location                    = "US-CENTRAL1"
  name                        = "mediclaim-claims-509016"
  project                     = "mediclaim-509016"
  public_access_prevention    = "enforced"
  requester_pays              = false
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  hierarchical_namespace {
    enabled = false
  }
  soft_delete_policy {
    retention_duration_seconds = 604800
  }
}

# __generated__ by Terraform from "projects/mediclaim-509016/secrets/mediclaim-db-password"
resource "google_secret_manager_secret" "db_password" {
  lifecycle {
    prevent_destroy = true
  }

  annotations         = {}
  deletion_policy     = "DELETE"
  deletion_protection = false
  labels              = {}
  project             = "mediclaim-509016"
  secret_id           = "mediclaim-db-password"
  tags                = null
  ttl                 = null
  version_aliases     = {}
  version_destroy_ttl = null
  replication {
    auto {
    }
  }
}

# __generated__ by Terraform from "projects/mediclaim-509016/locations/us-central1/repositories/healthcare-claims"
resource "google_artifact_registry_repository" "healthcare_claims" {
  lifecycle {
    prevent_destroy = true
  }

  cleanup_policy_dry_run = true
  deletion_policy        = "DELETE"
  description            = null
  format                 = "DOCKER"
  kms_key_name           = null
  labels                 = {}
  location               = "us-central1"
  mode                   = "STANDARD_REPOSITORY"
  project                = "mediclaim-509016"
  repository_id          = "healthcare-claims"
  docker_config {
    immutable_tags = false
  }
  vulnerability_scanning_config {
    enablement_config = "INHERITED"
  }
}

# __generated__ by Terraform
resource "google_sql_database_instance" "mediclaim" {
  lifecycle {
    prevent_destroy = true
  }

  backupdr_backup                                  = null
  database_version                                 = "MYSQL_8_0"
  deletion_policy                                  = "DELETE"
  deletion_protection                              = true
  enforce_new_sql_network_architecture             = true
  final_backup_description                         = null
  include_replicas_for_major_version_upgrade       = null
  instance_type                                    = "CLOUD_SQL_INSTANCE"
  maintenance_version                              = "MYSQL_8_0_46.R20260726.00_28"
  name                                             = "mediclaim-mysql"
  node_count                                       = 0
  project                                          = "mediclaim-509016"
  region                                           = "us-central1"
  replica_names                                    = []
  root_password                                    = null # sensitive
  root_password_wo                                 = null
  root_password_wo_version                         = null
  switch_transaction_logs_to_cloud_storage_enabled = null
  replication_cluster {
    failover_dr_replica_name = null
  }
  settings {
    activation_policy                = "ALWAYS"
    auto_upgrade_enabled             = false
    availability_type                = "ZONAL"
    collation                        = null
    connector_enforcement            = "NOT_REQUIRED"
    data_disk_provisioned_iops       = 0
    data_disk_provisioned_throughput = 0
    deletion_protection_enabled      = false
    disk_autoresize                  = true
    disk_autoresize_limit            = 0
    disk_size                        = 10
    disk_type                        = "PD_SSD"
    edition                          = "ENTERPRISE"
    enable_dataplex_integration      = true
    enable_google_ml_integration     = false
    pricing_plan                     = "PER_USE"
    replication_lag_max_seconds      = 31536000
    retain_backups_on_delete         = false
    tier                             = "db-f1-micro"
    time_zone                        = null
    user_labels                      = {}
    backup_configuration {
      binary_log_enabled             = false
      enabled                        = true
      location                       = null
      point_in_time_recovery_enabled = false
      start_time                     = "03:00"
      transaction_log_retention_days = 7
      backup_retention_settings {
        retained_backups = 7
        retention_unit   = "COUNT"
      }
    }
    data_cache_config {
      data_cache_enabled = false
    }
    ip_configuration {
      allocated_ip_range                            = null
      custom_subject_alternative_names              = []
      enable_private_path_for_google_cloud_services = false
      ipv4_enabled                                  = false
      private_network                               = "projects/mediclaim-509016/global/networks/default"
      server_ca_mode                                = "GOOGLE_MANAGED_INTERNAL_CA"
      server_ca_pool                                = null

      ssl_mode = "ALLOW_UNENCRYPTED_AND_ENCRYPTED"
    }
    location_preference {
      follow_gae_application = null
      secondary_zone         = null
      zone                   = "us-central1-f"
    }
  }
}
