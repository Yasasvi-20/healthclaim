import {
  to = google_sql_database_instance.mediclaim
  id = "projects/mediclaim-509016/instances/mediclaim-mysql"
}

import {
  to = google_storage_bucket.claims
  id = "mediclaim-claims-509016"
}

import {
  to = google_artifact_registry_repository.healthcare_claims
  id = "projects/mediclaim-509016/locations/us-central1/repositories/healthcare-claims"
}

import {
  to = google_secret_manager_secret.db_password
  id = "projects/mediclaim-509016/secrets/mediclaim-db-password"
}

import {
  to = google_compute_global_address.ingress_ip
  id = "projects/mediclaim-509016/global/addresses/mediclaim-ingress-ip"
}
