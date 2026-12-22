# Backend bootstrap

Creates the S3 bucket (versioned, encrypted, private) that
`terraform/backend.tf` points the main config at. This folder is **not**
part of the main config on purpose — it has to exist and be applied before
the main config can use it as a backend.

Its own state stays **local**, right here in `bootstrap/`. Don't delete
`terraform.tfstate` in this folder — it's the only record Terraform has of
the backend bucket, and you'll need it to change or tear it down later.

## Locking: S3-native, no DynamoDB

State locking uses the S3 backend's own `use_lockfile = true` (Terraform
>= 1.10), which writes a lock file to the bucket via a conditional PUT.
There's no separate DynamoDB table to create, pay for, or grant IAM
permissions on. If you're on Terraform < 1.10, you'll need the older
DynamoDB-table approach instead — ask and I'll add it back.

## Run once, per AWS account

```
cd terraform/bootstrap
terraform init
terraform apply
```

Copy the `bucket_name` output into `terraform/backend.tf`, replacing
`REPLACE_WITH_bucket_name_OUTPUT`.

## Then migrate the main config onto it

```
cd ../
terraform init -backend-config=prod.backend.hcl
```

(or `dev.backend.hcl`, depending which environment's local state you're
migrating first). Terraform will ask to copy your existing local state
into the new S3 backend. Say yes. After that, `terraform.tfstate` /
`terraform.tfstate.backup` / `terraform.tfstate.d/` in `terraform/` are no
longer the source of truth — you can delete them once `terraform plan`
shows no unexpected changes against the migrated backend.
