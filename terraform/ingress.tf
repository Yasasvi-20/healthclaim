provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "gke_mediclaim-509016_us-central1-b_mediclaim-gke"

  ignore_annotations = [
    "^ingress\\.kubernetes\\.io/",
    "^ingress\\.gcp\\.kubernetes\\.io/",
    "^kubectl\\.kubernetes\\.io/last-applied-configuration$"
  ]
}

resource "kubernetes_ingress_v1" "mediclaim" {
  metadata {
    name      = "mediclaim-ingress"
    namespace = "mediclaim"

    annotations = {
      "kubernetes.io/ingress.class"                 = "gce"
      "kubernetes.io/ingress.global-static-ip-name" = google_compute_global_address.ingress_ip.name
      "kubernetes.io/ingress.allow-http"            = "true"
      "networking.gke.io/managed-certificates"      = "mediclaim-certificate"
      "networking.gke.io/v1beta1.FrontendConfig"    = "mediclaim-https-redirect"
    }
  }

  spec {
    rule {
      host = "mediclaim-portal.duckdns.org"

      http {
        path {
          path      = "/"
          path_type = "Prefix"

          backend {
            service {
              name = "frontend"

              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true

    # Provider filters these Kubernetes system annotations on import.
    # Their live values are verified separately using kubectl.
    ignore_changes = [
      metadata[0].annotations["kubernetes.io/ingress.allow-http"],
      metadata[0].annotations["kubernetes.io/ingress.class"],
      metadata[0].annotations["kubernetes.io/ingress.global-static-ip-name"]
    ]
  }

  depends_on = [
    google_container_cluster.mediclaim
  ]
}

import {
  to = kubernetes_ingress_v1.mediclaim
  id = "mediclaim/mediclaim-ingress"
}
