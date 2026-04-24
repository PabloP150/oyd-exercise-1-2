# Exercise 1.2 — Break Apart the Monolith

**Course:** Optimizaciones y Desempeño — Cloud Deployment Automation
**Session:** 1 — April 23, 2026
**Autores:** Pablo Pineda, Christian Martinez

---

## Estructura del proyecto

```
ejercice 1.2/
├── provider.tf     ← terraform block y provider block
├── variables.tf    ← definición de las 4 variables
├── locals.tf       ← composición del bucket_name
├── main.tf         ← recurso aws_s3_bucket
├── outputs.tf      ← outputs bucket_name y bucket_arn
├── dev.tfvars      ← valores para ambiente dev
└── prod.tfvars     ← valores para ambiente prod
```

---

## Task 1 — File separation

El archivo original `everything.tf` se dividió en los siete archivos anteriores. No hay código duplicado entre archivos y cada uno cumple un rol único.

---

## Task 2 — Parameterize

Se definieron las cuatro variables en `variables.tf`, cada una con su campo `description`:

| Variable | Tipo | Default | Descripción |
|---|---|---|---|
| `environment` | string | — | Ambiente de despliegue (`dev` o `prod`), con validación |
| `project_name` | string | — | Nombre del proyecto, usado como prefijo del bucket |
| `region` | string | `"us-east-1"` | Región AWS donde se despliegan los recursos |
| `bucket_suffix` | string | — | Sufijo del bucket (ej. `uploads`, `assets`) |

### Task 2a — Validation block

La variable `environment` incluye un bloque `validation` que rechaza cualquier valor distinto de `"dev"` o `"prod"`:

```hcl
validation {
  condition     = contains(["dev", "prod"], var.environment)
  error_message = "environment must be either 'dev' or 'prod'."
}
```

**Prueba de la validación** (ejecutando `terraform plan -var="environment=staging"`):

```
Error: Invalid value for variable

  on variables.tf line 1:
   1: variable "environment" {
    ├────────────────
    │ var.environment is "staging"

environment must be either 'dev' or 'prod'.

This was checked by the validation rule at variables.tf:5,3-13.
```

---

## Task 3 — Bucket name en locals.tf

El nombre del bucket se compone en `locals.tf` combinando las tres variables:

```hcl
locals {
  bucket_name = "${var.project_name}-${var.environment}-${var.bucket_suffix}"
}
```

En `main.tf` el recurso referencia `local.bucket_name` directamente, sin interpolación inline:

```hcl
resource "aws_s3_bucket" "main" {
  bucket = local.bucket_name
  ...
}
```

---

## Task 4 — tfvars files

`dev.tfvars` y `prod.tfvars` difieren en **tres variables**: `environment`, `region` y `bucket_suffix`.

| Variable | dev.tfvars | prod.tfvars |
|---|---|---|
| `environment` | `"dev"` | `"prod"` |
| `project_name` | `"myapp"` | `"myapp"` |
| `region` | `"us-east-1"` | `"us-west-2"` |
| `bucket_suffix` | `"uploads"` | `"assets"` |

---

## Task 5 — Verify

### Comandos ejecutados

```bash
terraform validate
terraform plan -var-file=dev.tfvars
```

### Output de `terraform validate`

```
Success! The configuration is valid.
```

### Resource block del `terraform plan -var-file=dev.tfvars`

```
  # aws_s3_bucket.main will be created
  + resource "aws_s3_bucket" "main" {
      + acceleration_status         = (known after apply)
      + acl                         = (known after apply)
      + arn                         = (known after apply)
      + bucket                      = "myapp-dev-uploads"
      + bucket_domain_name          = (known after apply)
      + bucket_prefix               = (known after apply)
      + bucket_regional_domain_name = (known after apply)
      + force_destroy               = false
      + hosted_zone_id              = (known after apply)
      + id                          = (known after apply)
      + object_lock_enabled         = (known after apply)
      + policy                      = (known after apply)
      + region                      = (known after apply)
      + request_payer               = (known after apply)
      + tags                        = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "myapp"
        }
      + tags_all                    = {
          + "Environment" = "dev"
          + "ManagedBy"   = "terraform"
          + "Project"     = "myapp"
        }
      + website_domain              = (known after apply)
      + website_endpoint            = (known after apply)
    }

Plan: 1 to add, 0 to change, 0 to destroy.

Changes to Outputs:
  + bucket_arn  = (known after apply)
  + bucket_name = "myapp-dev-uploads"
```

### Confirmación del bucket name

La expresión en `locals.tf`:

```
"${var.project_name}-${var.environment}-${var.bucket_suffix}"
  = "myapp"  +  "dev"  +  "uploads"
  = "myapp-dev-uploads"
```

El valor mostrado en el plan (`bucket = "myapp-dev-uploads"`) **coincide exactamente** con el resultado esperado de la expresión del `local.bucket_name`.
