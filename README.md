# DataOps con Terraform y AWS

## Pre-entrega 1
Infraestructura Base con Entorno de Desarrollo e IAM Core.

## 1. Objetivo

Implementar una arquitectura base de datos en AWS
mediante Infrastructure as Code (IaC), aplicando
principios de gobernanza, seguridad, modularizacion,
minimo privilegio y control de costos.

## 2. Tecnologias

- Terraform
- Amazon Web Services (AWS)
- AWS CLI
- Amazon S3
- Amazon DynamoDB
- Amazon VPC
- AWS IAM
- Git y GitHub
- Visual Studio Code
- WSL2 / Ubuntu

## 3. Estructura del proyecto

    dataops-aws/
    ├── bootstrap/
    ├── environments/
    │   └── dev/
    ├── modules/
    │   ├── network/
    │   └── iam/
    ├── docs/
    │   └── evidencias/
    ├── .gitignore
    └── README.md

## 4. Arquitectura

Region: us-east-2 (Ohio).

```mermaid
flowchart TD
    TF[Terraform CLI]

    subgraph Bootstrap
        STATE[S3 Remote State]
        LOCK[DynamoDB Locking]
    end

    subgraph DEV
        subgraph VPC["VPC 10.20.0.0/16"]
            A["Subnet privada A - 10.20.1.0/24"]
            B["Subnet privada B - 10.20.2.0/24"]
            RT[Tabla de rutas privada]
            EP[Gateway Endpoint S3]
            A --- RT
            B --- RT
            RT --> EP
        end
        DATA[S3 Datos DEV]
        IAM[IAM Role ETL]
        POLICY[Politica de lectura S3]
        IAM --> POLICY
        POLICY -. Permisos .-> DATA
        EP --> DATA
    end

    TF --> STATE
    TF --> LOCK
    TF --> DEV
```

## 5. Backend remoto y gobernanza

- Estado remoto de Terraform almacenado en S3.
- Versionado habilitado.
- Cifrado SSE-S3 mediante AES256.
- Bloqueo de acceso publico.
- DynamoDB con clave primaria LockID.
- Facturacion DynamoDB PAY_PER_REQUEST.
- Locking nativo S3 mediante use_lockfile.

Se conserva DynamoDB por requerimiento del curso,
aunque su configuracion como mecanismo de locking
se encuentra deprecada en Terraform.

## 6. Infraestructura de red

- VPC: 10.20.0.0/16.
- Subnet privada A: 10.20.1.0/24.
- Subnet privada B: 10.20.2.0/24.
- Zonas de disponibilidad: us-east-2a y us-east-2b.
- Asignacion automatica de IP publica deshabilitada.
- Tabla de rutas privada.
- Gateway Endpoint para Amazon S3.
- Sin NAT Gateway ni Internet Gateway.

## 7. IAM Core

Rol: dataops-dev-etl-role.

Politica: dataops-dev-etl-s3-read.

Relacion de confianza: glue.amazonaws.com.

Permisos concedidos:

- s3:GetObject sobre objetos del bucket DEV.
- s3:ListBucket sobre el bucket DEV.

La politica no concede permisos de escritura,
eliminacion ni acceso al estado de Terraform.

AWS Glue no fue desplegado en esta etapa.

## 8. Validaciones realizadas

| Validacion | Resultado |
|---|---|
| Despliegue Bootstrap | 5 recursos administrados |
| Despliegue DEV | 14 recursos administrados |
| Estado remoto S3 | Validado |
| Seguridad de ambos buckets | Validada |
| Configuracion DynamoDB | Validada |
| Historial S3 Lockfile | Validado |
| VPC y subredes | Validadas |
| Tabla de rutas | Validada |
| Gateway Endpoint | Configuracion validada |
| Simulacion aislada IAM | 6 de 6 pruebas exitosas |
| Idempotencia Terraform | No changes - Exit code 0 |

### Limitaciones identificadas

La simulacion del rol IAM devolvio explicitDeny
con AllowedByOrganizations=false.

La simulacion aislada de la politica personalizada
confirmo los seis resultados esperados.

No se verificaron permisos efectivos desde Glue,
ni conectividad real desde las subredes privadas.

Se verifico el historial de adquisicion y liberacion
del lockfile S3, pero no se realizo una prueba
de concurrencia entre multiples usuarios ni una
verificacion independiente del bloqueo DynamoDB.

## 9. Despliegue

### Bootstrap

    cd bootstrap
    terraform init
    terraform validate
    terraform plan -out=tfplan
    terraform apply tfplan
    terraform output

### Entorno DEV

Desde la raiz del proyecto:

    cd environments/dev

Inicializar el backend reemplazando NOMBRE_BUCKET
por el valor obtenido del output del bootstrap.

    terraform init -reconfigure \
      -backend-config="bucket=NOMBRE_BUCKET" \
      -backend-config="key=environments/dev/terraform.tfstate" \
      -backend-config="region=us-east-2" \
      -backend-config="dynamodb_table=dataops-terraform-locks" \
      -backend-config="use_lockfile=true" \
      -backend-config="encrypt=true"

    terraform validate
    terraform plan -out=tfplan
    terraform apply tfplan

Revisar siempre el plan antes de aplicar.

## 10. Control de costos

- Despliegue manual y controlado.
- Presupuesto AWS con alerta de USD 0.01.
- Sin instancias EC2 ni servicios ETL desplegados.
- Sin NAT Gateway.
- DynamoDB bajo demanda.
- Eliminacion controlada al finalizar las pruebas.

Las alertas de presupuesto no bloquean consumos.
No se garantiza un costo total de cero.

## 11. Evidencias

Las capturas de pantalla de las validaciones
se encuentran en:

[Documentacion de evidencias](docs/evidencias/)

## 12. Destruccion de infraestructura

Orden obligatorio:

1. Verificar que el bucket DEV no contenga objetos
   ni versiones que deban conservarse.
2. Generar y revisar el plan de destruccion DEV.
3. Aplicar el plan de destruccion DEV.
4. Verificar que no queden recursos DEV administrados.
5. Respaldar el estado final si corresponde.
6. Vaciar el bucket de estado remoto, incluyendo
   versiones y marcadores de eliminacion.
7. Generar y revisar el plan de destruccion Bootstrap.
8. Aplicar el plan de destruccion Bootstrap.
9. Verificar la eliminacion de recursos en AWS.

No eliminar el backend remoto antes de destruir DEV.

## 13. Seguridad del repositorio

No publicar:

- Archivos terraform.tfstate.
- Backups de estado.
- Credenciales AWS.
- Archivos .env.
- Archivos .tfvars.
- Planes de Terraform.
- Directorios .terraform.

Los archivos .terraform.lock.hcl se conservan
para garantizar la reproducibilidad de dependencias.
