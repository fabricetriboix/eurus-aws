# eurus-aws

Multi-tenant platform built using AWS managed services.

**Important design decision**: The target for this platform are
medium-sized to large businesses with medium to strong requirements in
terms of regulations and compliance. In addition, such businesses are
often cost-conscious and want to minimise their costs. Consequently,
sharing resources will have a strong weight when deciding on a
trade-off.

Nothing would prevent small businesses to also use `eurus-aws`, and it
is also possible to run a single app with it.

See [docs/HowToUse.md](docs/HowToUse.md) for details on how to use
`eurus-aws`.

Important note: One of the main drag on Platform Engineer productivity
is waiting for CI/CD pipelines to complete. So I am trying my best to
make sure those pipelines are fast, and that an engineer would be able
to stare at the screen while the pipeline is executing rather than
switching context (which is very bad for productivity). The trade-off
for this decision is more complex pipelines.

## Specifications

This platform leverages AWS managed services as far as possible.
Tenant apps are run in ECS using Fargate. It is desgined to scale to
at least 50 tenants, each running at least 10 applications.

Features:
  - One AWS account per environment
  - One AWS account for common services for all non-prod environments
  - One AWS account for common services for all prod environments
  - Containerised stateless workloads run in ECS + ALB
  - Container images managed with ECR
  - Database services provided by RDS, ElastiCache, DocumentDB, and
    other AWS managed services
  - Object-based storage provided by S3
  - Secure build pipeline with vulnerability scanning, SBOM
    management and automated deployments
  - Automated promotion mechanisms for both the infrastructure layer
    and the workload layer
  - Ingress provided by CloudFront and ALB
  - Egress provided by NAT Gateways [ref](https://docs.aws.amazon.com/vpc/latest/userguide/nat-gateway-scenarios.html#private-nat-allowed-range)
  - Observability:
      * Logging: provided by CloudWatch Logs
      * Metrics from AWS managed services: CloudWatch (no choice)
      * Other metrics: Amazon Managed Prometheus
      * Distributed tracing: AWS X-Ray
      * Visualisation: Amazon Managed Grafana
      * Alerting for AWS managed services: CloudWatch Alarms
      * Alerting for other metrics: Amazon Managed Prometheus' Alertmanager
  - High availability achieved using multiple availability zones and
    multiple regions with failovers for each components of the
    architecture
  - Workload scaling provided by AWS Application Auto Scaling
  - Disaster recovery (RPO = RTO = 4 hours)
  - Costs allocated to tenants using tags
  - Secrets management done using AWS Secrets Manager
  - DNS with Route53
  - TLS with Amazon Certificate Manager
  - Canaries for the various platform components with a single pane of
    glass dashboard in Grafana.

Out of scope:
  - Stateful workloads (AWS provides plenty of stateful services, such
    as RDS and S3, so it is very unlikely a generic stateful solution
    would be required)

Must exists prior:
  - An AWS Organization with:
    * a management account
    * one account per environment
    * one account for non-prod common services
    * one account for prod common services
  - One or more IAM users/roles with enough permissions to deploy
    everything in these stacks using OpenTofu and Terragrunt.

## Additional documentation

Here are links to documentations with more details:
  - [How to use](docs/HowToUse.md)
  - [ADR for networking](docs/ADR-networking.md)
  - [ADR for the build system](docs/ADR-build-system.md)
  - [ADR for observability and alerting](docs/ADR-observability-and-alerting.md)
  - [ADR for tenant segregation and onboarding](docs/ADR-tenant-segregation-and-onboarding.md)
