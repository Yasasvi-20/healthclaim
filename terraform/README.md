# MediClaim Infrastructure as Code

## Infrastructure Management

Terraform manages 20 resources, compared with 14 in
the original Milestone 6 implementation.

Six existing resources were imported:
- Cloud SQL instance
- Cloud Storage claims bucket
- Artifact Registry repository
- Secret Manager secret metadata
- Reserved global static IP
- Kubernetes Ingress

The imports required no infrastructure recreation.
Application health and database connectivity were
verified after the imports.

## Intentional Exclusions

- Secret payloads: Managed separately in Secret
  Manager to avoid storing passwords in Terraform state.
- Terraform state bucket: Provisioned separately as
  a bootstrap dependency for the remote backend.
- Existing VPC and subnet: Referenced as Terraform
  data sources rather than taking ownership of
  shared networking infrastructure.
- GKE-generated load balancer components: Managed
  by the Kubernetes Ingress controller to avoid
  conflicting resource ownership.
- Application deployments: Managed through
  Kubernetes manifests and GitHub Actions.
- Database schema and records: Managed through SQL
  migrations and database operations.
- ManagedCertificate and FrontendConfig: Managed
  through Kubernetes manifests.
- Ingress system annotations: Three specific keys
  are excluded from Terraform update comparisons
  due to provider filtering and verified using kubectl.

## Cost Controls

- Terminated the original Compute Engine VM after
  migrating the application to GKE.
- Used two e2-standard-2 GKE nodes for the course
  demonstration.
- Configured backend HPA with a minimum of two
  and maximum of four replicas.
- Used a small Cloud SQL db-f1-micro instance.
- Configured CPU and memory requests and limits.
- Configured a $50 billing budget with notifications
  at 20%, 50%, and 100%.
- Removed temporary load-testing and error-testing
  pods after demonstrations.

Budget alerts notify administrators but do not
automatically cap spending.

## Validation

- Terraform configuration validation: passed.
- Managed resource count: 20.
- Terraform plan: no pending infrastructure changes.
- Public HTTPS endpoint: HTTP 200.
- Backend API: running.
- Cloud SQL connection: connected.

## Production Considerations

The current architecture is a course-scale prototype.
Production deployment would require regional high
availability, database PITR, stronger network
isolation, application authentication, vulnerability
scanning, security auditing, and tested disaster
recovery procedures.
