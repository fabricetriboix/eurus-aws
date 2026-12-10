# Tenant segregation and onboarding

## Generalities

Tenant workloads must run in a closed subnet (i.e. with no direct
access to/from anything outside the VPC). In order to increase
security and minimise the chances of one tenant exhausting the IP
address pool of such a subnet, there will be one tenant subnet per
tenant per availability zone.

On the database side of things, AWS provides an excellent serverless
SQL database service: Aurora Serverless V2. It scales from almost 0 to
almost infinity. For NoSQL, AWS provides DynamoDB which is lightning
fast and scale again from 0 to infinity. The problem with DynamoDB is
that it is proprietary and quite rudimentary, so moving from MongoDB
and suchlike to DynamoDB would be a pain. AWS does provide DocumentDB
which is 100% compatible with MongoDB, but it is not truly serverless.

There is also a question of apportioning costs to tenants according to
how much of the database they use. Using a single database instance
shared amongst all tenants will make it difficult to apportion costs
effectively. On top of that, it exposes tenants to the "noisy
neighbour" problem, where a single tenant can crowd out the other
tenants and starve them of database access.

Overall, I decided to segregate tenant's databases. Most applications
still use SQL databases, and Aurora Serverless V2 does an excellent
job here for Postgres and MySQL. If a tenant has other requirements,
such as Redis, MongoDB, DB2 or Oracle, they will have to pay extra for
a dedicated database instance/cluster.

The resources that are dedicated to a given tenant will be created
when this specific tenant is onboarded (as opposed to the platform
itself being updated). These resources are:
  - Dedicated tenant subnets
  - Dedicated database subnets
  - Dedicated ECS cluster backed by Fargate

## Definition of a tenant

What is a tenant from the platform perspective? A tenant is a
collection of components:
  - A dedicated ECS cluster
  - A set of dedicated subnets they can run their workloads in
  - 

## Configuration

Tenants are defined with a single configuration file: a YAML file in
the `tenant` folder at the top of the project. This file defines:
  - The tenant's name
