# How to use `eurus-aws` for your own projects

Your circumstances are probably such that `eurus-aws` can't be
directly used within your organisation because it won't be compliant
with your corporate policies, regulatory requirements, or the way
things are done in your organisation generally speaking. For example,
you might use GitLab instead of GitHub, or the security is not tight
enough, etc. This all means that you will likely need to take the code
and adapt it to your situation.

I obviously can't cover all specific circumstances on how to use
`eurus-aws`, so I will detail here how it can be used in exactly the
same manner it is deployed for this repository.

**VERY IMPORTANT**: You can't just apply this repository and expect
things to work for your organisation. You need to make the necessary
adaptations for `eurus-aws` to work for your organisation. As far as
possible, I highlighted the changes you need to make in this document.

## Prerequisites

Fork the [eurus-aws](https://github.com/fabricetriboix/eurus-aws)
repo. Instructions are
[here](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/working-with-forks/fork-a-repo).
It seems tags are not copied anymore, so here is how to get the tags
(this is necessary, otherwise nothing will work):

```bash
$ git remote add upstream https://github.com/fabricetriboix/eurus-aws
$ git fetch --tags upstream
$ git push --tags
```

You will also need to have fulfilled all the prerequisistes listed
in the top-level [README](../README.md) file.

You will need a way to authenticate whomever needs to access the
infrastructure: DevOps engineers, SRE engineers, developers of tenant
applications (to see metrics and logs), etc. This is of course highly
dependent on your organisation, with Microsoft AD/Entra being the
usual choice. For this project, I am simply using AWS IAM Identity
Center.vI strongly recommend that you do not use AWS IAM Identity
Center for your project as it is single-region and can't fail over
another region. This is how I set it up (please note AWS provides only
limited APIs for IAM Identity Center, so this is all manual
operations):
  - Enable AWS IAM Identity Center in the management account
  - Instance type should be "organization instance"
  - Identity source should be "IAM Identity Center"
  - Create users and groups

## Setup GitHub

### Create environments and variables/secrets

Create environments in GitHub for each environment, plus a `bootstrap`
environment (which is used only for bootstrap CI). Example for this
project:
  - cnp
  - cp
  - dev
  - stg
  - prd
  - bootstrap

For each environment, add an `AWS_ACCOUNT_ID` variable which holds the
ID of the AWS account that hosts this particular environment.

You also need to create the following repository variables:
  - `AWS_MANAGEMENT_ACCOUNT_ID`: ID of the management account
  - `AWS_REGION1`: Primary region where the platform is deployed
  - `AWS_REGION2`: Secondary region where the platform is deployed
  - `DOWN_REGION`: AWS region that is currently down. Must be either 1
    (primary region is down) or 2 (secondary region is down). Only set
    this variable when the region in question is actually down or you
    are testing disaster recovery.
  - `ORG`: Your organisation name, all lowercase, max 16 characters
  - `PROJECT`: Your project name, all lowercase, max 16 characters
  - `DNS_BASE`: The base domain name to access apps in your platform.
    For example, if set to `mycorp.com`, an `app1` app in the `dev`
    environment of tenant `renter` can be accessed through
    `app1.renter.dev.mycorp.com`.
  - `COMMON_NONPROD_ACCOUNT_IDS`: Comma-separated list of the IDs of
    the AWS accounts of type `common` and realm `nonprod`
  - `COMMON_PROD_ACCOUNT_IDS`: Comma-separated list of the IDs of the
    AWS accounts of type `common` and realm `prod`
  - `APP_NONPROD_ACCOUNT_IDS`: Comma-separated list of the IDs of the
    AWS accounts of type `app` and realm `nonprod`
  - `APP_PROD_ACCOUNT_IDS`: Comma-separated list of the IDs of the AWS
    accounts of type `app` and realm `prod`

You can customise environments to your liking, for example by
requesting certain users to approve the workflows before being
deployed, etc.

### Allow GitHub workflows to call the AWS API

You will need to figure out how the GitHub workflows will authenticate
to AWS. This is highly dependent on your organisation, compliance
aspect, security aspects, etc.

In the case of this repo, I configured GitHub to be an identity
provider in the AWS management account. Then the bootstrap unit (see
next section) creates the necessary IAM policies and roles to allow
OpenTofu to do its job.

Finally I configured the GitHub workflows to assume the management
role created by the bootstrap unit. The GitHub workflows will then
assume the roles in the destination account to run the deployment.

## Bootstrap

The next step is to create S3 backends for the OpenTofu states. There
will be one bucket per AWS account. This is done by the
[bootstrap](../bootstrap) unit. In addition, the bootstrap unit will
create IAM policies and roles to give the GitHub workflows the
necessary permissions to execute Terragrunt and OpenTofu.

It should be noted that, as it stands, the IAM roles deployed by the
`bootstrap` have `AdministratorAccess` permissions. This is obviously
unacceptable and you should give these roles appropriate permissions
based on the principle of least privilege, according to your
compliance and security needs. You should do this in the [bootstrap
module](../module/bootstrap/tf-iam.tf).

You will need to create a file named `accounts.hcl` in the
[bootstrap/all](bootstrap/all/) directory. This file should look like
this:

```hcl
locals {
  accounts = {
    common-nonprod = {
      id    = "001122334455"
      type  = "common"
      realm = "nonprod"
    }
    common-prod = {
      id    = "001122334455"
      type  = "common"
      realm = "prod"
    }
    dev = {
      id    = "001122334455"
      type  = "app"
      realm = "nonprod"
    }
    stg = {
      id    = "001122334455"
      type  = "app"
      realm = "nonprod"
    }
    prod = {
      id    = "001122334455"
      type  = "app"
      realm = "prod"
    }
  }
}
```

Obviously, use the real account IDs for your setup.

Then run the following manually:

```sh
$ cd bootstrap/all
$ export AWS_REGION1=eu-west-1     # or whatever is your chosen prinary region
$ export AWS_REGION2=eu-west-2     # or whatever is your chosen secondary region
$ export ORG=ft
$ export PROJECT=eurus
$ export AWS_PROFILE=mgt-account  # an AWS profile with access to the management account
$ terragrunt init
$ terragrunt plan
$ terragrunt apply
```

You will then need to decide where to store the OpenTofu state file
for this operation, which is outside the scope of this document.

## Create the infrastructure

First, you will need to decide on your network topology and your
CIDRs. You will also need to modify the code and add any necessary
resources to access your on-prem services (if any). This typically
takes the form of a Transit Gateway with VPNs (or Direct Connect for
large organisations), but every infrastructure is different and it's
not possible for `eurus-aws` to cater for every possible scenario.

Generally speaking, you should avoid any overlap in CIDRs. This is
because you might want to create routes between VPCs and overlapping
CIDRs will make this very difficult.

Every environment has a `config.yaml` file that fully describes it. As
far as possible, every configuration parameter should go into this
file in order to make it easy to review and modify the configuration
of a given environment.

Open your browser to your github monorepo and click "Actions" in the
menu bar. Click on the "++ OpenTofu CD - On-demand deployment"
workflow. Run a workflow for each environment one at a time, starting
with common-nonprod, common-prod, and then all the other environments.

## Remove a feature from an environment

If, for some reason, you want to remove a feature from an already
deployed environment, use the "++ OpenTofu CD - Remove env feature"
workflow.

1. Ensure the feature is still defined in the environment's
   `terragrunt.stack.hcl` file. Destroy must run **before** removing
   the unit from the stack.
2. Set `enabled: true` for the feature in `config.yaml`.
3. Run the workflow with `action: plan` and `feature` set to the
   feature name (eg: `amg`). Review the plan output.
4. Run the workflow again with `action: destroy`, the same `feature`
   value, and type the feature name in `confirmation`.
5. Set `enabled: false` for the feature in `config.yaml`, or otherwise
   just remove it entirely from the `config.yaml` file.

Locally, the equivalent commands are (example here for the `amg`
feature):

```sh
$ export AWS_REGION=eu-west-1
$ make plan-destroy-env-unit-common-nonprod STACK_UNIT=amg
$ make destroy-env-unit-common-nonprod STACK_UNIT=amg
```

Please note the `++ OpenTofu CD - On-demand deployment` workflow with
`action: destroy` destroys the **entire** environment stack, including
networking. Use it only when you intend to remove everything.

## How to teardown the entire platform

In GitHub Actions, select the `++ OpenTofu CD - On-demand deployment`
and run it for all the app accounts making sure you select the
`destroy` action. Then do the same for all the common accounts.

The final step is to undo the bootstrap. You will need to restore your
OpenTofu state file as well as your `accounts.hcl` file, and then run
the following commands manually:

```sh
$ cd bootstrap/all
$ export AWS_REGION1=eu-west-1    # or whatever is your chosen primary region
$ export AWS_REGION2=eu-west-2    # or whatever is your chosen secondary region
$ export AWS_PROFILE=mgt-account  # an AWS profile with access to the management account
$ terragrunt init
$ terragrunt plan -destroy
$ terragrunt destroy
```
