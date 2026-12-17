# Networking

This section explains how networking works for `eurus-aws`. Please
note that only IPv4 is supported. There is no support for IPv6.

![Networking](assets/eurus-aws-networking.png)

There is one VPC per environment. Each VPC has a primary CIDR
associated with it. It is possible to associate secondary CIDR to the
VPC in order to setup egress to some external networks (typically to
on-prem services). Such CIDRs are typically allocated by the network
team to allow access to on-prem services.

Each VPC must spread over a minimum of two availability zones in order
to increase availability.

Each VPC has the following subnets:
  - Tenant subnets: These subnets host the tenant workloads and have
    no routing to/from outside the VPC. Ingress traffic must come from
    other AWS services. Egress traffic must go exclusively through NAT
    gateways located in the egress subnets. Each tenant will have its
    own set of tenant subnets (one such subnet per availability zone).
  - Data subnets: These subnets are used to host data stores. Only
    AWS managed data stores (such as RDS) are allowed in these
    subnets.
  - Egress subnets: These subnets hold NAT Gateways to manage egress
    traffic to external networks.

A few notes:
  - Data subnets and egress subnets typically need small CIDRs.
  - There is no direct access to the internet to/from the VPC.
  - How the VPC is linked to the on-prem networks is beyond the scope
    of this project.

`eurus-aws` provides a per-tenant egress solution based on NAT
Gateways. Small-to-medium businesses are unlikely to have on-prem
services, and thus won't incur any costs. On the other hand, large
businesses and enterprises might have some on-prem services and
usually can absorb the costs. In such a case, avoiding the "noisy
neighbour" problem is very important, which is why egress gateways
will be segregated per tenant.

## Ingress

### DNS

Each tenant will be allocated a DNS domain in the form
`*.TENANT.ENV.DNS_BASE`, where `TENANT` is the name of the tenant,
`ENV` is the name of the environment and `DNS_BASE` is the DNS base
name. For example, if `DNS_BASE` is `falcon1.ltd`, the environment is
`dev` and the tenant is `team1`, the application `app1` can be
accessed through `app1.team1.dev.falcon1.ltd`.

One environment (typically the production one) may be configured to
skip the environment segment of the DNS domain name. The example above
for the production environment would then be `*.TENANT.DNS_BASE`, for
example: `app1.team1.falcon1.ltd`.

### Ingress architecture

The ingress architecture must scale to the required number of tenants
and apps described in the top-level [README
file](../README.md#Specifications).

API Gateway could be used as part of the ingress path, but there are
many reasons why it is not suitable:
  - 10MB hard limit for the payload
  - Integration timeout is 30 seconds which might be too short, and
    raising this quota introduces trade-offs
  - Extra costs
  - The real value of API Gateway is API management (authentication,
    usage plans, etc.), and moving the management of APIs is
    considered outside the scope of the platform

So API Gatway won't be included in the ingress path, and it will be up
to the apps themselves to manage their APIs.

The ingress can be kept very simple: just ALBs (Application Load
Balancers). They support HTTPS and websockets. ALBs have a hard limit
of 100 target groups, meaning that an ALB can only serve 100
applications, which is not enough to serve an entire cluster. Given
that we need multiple ALBs to fulfil our scale requirement, the
easiest to have one ALB per tenant. Sharding an ALB between tenants
would be a nightmare to configure.

We will introduce CloudFront in front of the ALBs for two reasons:
  1. By using CloudFront, the ALBs can stay in private subnets. No
     internet ingress is required at the VPC level.
  2. Attack traffic is absorbed at the edges rather than the regions.

The main tradeoff of using CloudFront is that [the VPC requires an
internet
gateway](https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html),
even though the VPC won't be open to the internet, which is a strange
requirements from AWS and will incur additional costs...
