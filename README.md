# DataOps AWS - Pre-entrega 1

## Infraestructura Base con Entorno de Desarrollo e IAM Core

### 1. Objetivo

Implementar la infraestructura base de una plataforma de datos
mediante Infrastructure as Code (IaC), utilizando Terraform
y LocalStack como entorno de emulacion de AWS.

El proyecto contempla:

- Backend remoto de Terraform en S3.
- State locking mediante DynamoDB.
- Infraestructura modular y parametrizable.
- VPC con subredes privadas en distintas zonas de disponibilidad.
- Gateway Endpoint para acceso a S3.
- Roles y politicas IAM de minimo privilegio.
- Entorno de desarrollo reproducible.

### 2. Tecnologias utilizadas

| Tecnologia | Version utilizada |
|---|---|
| WSL | 2 |
| Ubuntu | Entorno Linux |
| Docker | 29.9.3 |
| Docker Compose | 5.7.0 |
| Terraform | 1.17.2 |
| AWS Provider | 6.73.0 |
| Python | 3.14.4 |
| Terraform Local | 0.27.0 |
| AWS CLI | 2.42.1 |
| LocalStack | 2026.11.1 |
| Git | Control de versiones |

### 3. Estructura del proyecto

```text
dataops-aws/
├── bootstrap/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   └── versions.tf
├── environments/
│   └── dev/
│       ├── backend.tf
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── versions.tf
├── modules/
│   ├── network/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── iam/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── versions.tf
├── docker-compose.yml
├── PLAN_OUTPUT.md
├── README.md
└── .gitignore
```

### 4. Arquitectura

```mermaid
flowchart TD
    TF[Terraform Local]

    subgraph LS[LocalStack - us-east-1]
        subgraph BOOT[Bootstrap]
            STATE[S3 - Terraform State]
            LOCK[DynamoDB - State Locking]
        end

        subgraph DEV[Entorno DEV]
            subgraph VPC[VPC 10.20.0.0/16]
                SA[Subred privada A - us-east-1a]
                SB[Subred privada B - us-east-1b]
                RT[Tabla de rutas privada]
                EP[S3 Gateway Endpoint]

                SA --> RT
                SB --> RT
                RT --> EP
            end

            DATA[S3 - Datos]
            ETL[IAM - Rol ETL]
            AUDIT[IAM - Rol Auditor]

            EP --> DATA
            ETL -. Lectura y escritura .-> DATA
            AUDIT -. Solo lectura .-> DATA
            AUDIT -. Consultas .-> VPC
        end
    end

    TF --> STATE
    TF --> LOCK
    TF --> DEV
```

### 5. Backend remoto y gobernanza

El modulo bootstrap crea los recursos necesarios para
administrar el estado remoto de Terraform.

| Componente | Configuracion |
|---|---|
| Bucket S3 | dataops-terraform-state |
| Region | us-east-1 |
| Cifrado | AES256 |
| Versionado | Habilitado |
| Acceso publico | Bloqueado |
| Tabla DynamoDB | dataops-terraform-locks |
| Clave primaria | LockID |
| Tipo de clave | String |
| State DEV | environments/dev/terraform.tfstate |

El estado de bootstrap se administra localmente.

El estado del entorno DEV se almacena en S3 y utiliza
DynamoDB como mecanismo de state locking.

### 6. Infraestructura de red

| Componente | Configuracion |
|---|---|
| VPC | 10.20.0.0/16 |
| Subred privada A | 10.20.1.0/24 |
| Subred privada B | 10.20.2.0/24 |
| Zona A | us-east-1a |
| Zona B | us-east-1b |
| IP publica automatica | Deshabilitada |
| Internet Gateway | No implementado |
| NAT Gateway | No implementado |
| VPC Endpoint | Gateway para S3 |

Las dos subredes se encuentran asociadas a una tabla
de rutas privada que permite el acceso a S3 mediante
un Gateway Endpoint, sin una ruta de salida a Internet.

### 7. IAM Core

Se implementan dos roles con responsabilidades diferenciadas.

#### Rol de procesamiento ETL

Nombre: dataops-dev-etl-role

Permisos:

- s3:GetObject
- s3:PutObject
- s3:ListBucket

El acceso a objetos se restringe al recurso:

```text
arn:aws:s3:::dataops-dev-data/streaming/*
```

La operacion ListBucket se restringe mediante una
condicion s3:prefix sobre streaming/*.

El rol contempla su futura utilizacion por AWS Lambda.

#### Rol de auditoria

Nombre: dataops-dev-audit-role

Permisos de lectura:

- s3:GetObject
- s3:ListBucket
- ec2:DescribeVpcs
- ec2:DescribeSubnets
- ec2:DescribeRouteTables
- ec2:DescribeVpcEndpoints

No se conceden permisos de escritura o eliminacion.

Las operaciones EC2 Describe seleccionadas requieren
Resource "*" debido a que no admiten restricciones
por ARN individual.

### 8. Parametrizacion

La configuracion utiliza variables tipadas y descriptas
para facilitar la reutilizacion de los modulos.

| Variable | Valor DEV |
|---|---|
| environment | dev |
| aws_region | us-east-1 |
| vpc_cidr | 10.20.0.0/16 |
| private_subnet_cidrs | 10.20.1.0/24, 10.20.2.0/24 |
| availability_zones | us-east-1a, us-east-1b |
| data_bucket_name | dataops-dev-data |
| data_prefix | streaming/ |

Los valores se definen en environments/dev/variables.tf
y se transmiten a los modulos Network e IAM.

Los modulos pueden reutilizarse para futuros entornos
sin modificar su implementacion interna.

### 9. Requisitos previos

- Docker y Docker Compose.
- Terraform compatible con versions.tf.
- Python y pip.
- AWS CLI.
- Git.
- Cuenta y token de autenticacion de LocalStack.

No se requiere una cuenta de AWS real.

### 10. Preparacion del entorno local

#### 10.1. Clonar el repositorio

```bash
git clone https://github.com/lramer/dataops-aws.git
cd dataops-aws
git switch fix/pre-entrega-1
```

#### 10.2. Preparar el entorno virtual

```bash
python3 -m venv ~/.venvs/dataops
source ~/.venvs/dataops/bin/activate

python -m pip install --upgrade pip
python -m pip install terraform-local==0.27.0
```

#### 10.3. Configurar credenciales locales

```bash
unset AWS_PROFILE AWS_DEFAULT_PROFILE
unset AWS_SESSION_TOKEN AWS_SECURITY_TOKEN
unset AWS_ROLE_ARN AWS_WEB_IDENTITY_TOKEN_FILE

export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
export AWS_REGION=us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
export AWS_EC2_METADATA_DISABLED=true
export AWS_PAGER=""
```

Las credenciales utilizadas son ficticias y corresponden
exclusivamente al entorno emulado.

#### 10.4. Configurar el token de LocalStack

```bash
read -rsp "Ingresar token de LocalStack: " LOCALSTACK_AUTH_TOKEN
echo
export LOCALSTACK_AUTH_TOKEN
```

El token no debe almacenarse en el repositorio.

#### 10.5. Iniciar LocalStack

```bash
docker compose up -d localstack

docker compose ps

curl -s http://localhost:4566/_localstack/health
```

Se utiliza el archivo Docker Compose proporcionado
en la consigna.

Para esta entrega solo es necesario iniciar LocalStack.

#### 10.6. Verificar la conexion local

```bash
aws --endpoint-url=http://localhost:4566 \
    sts get-caller-identity
```

La cuenta emulada esperada es 000000000000.

### 11. Despliegue de la infraestructura

#### 11.1. Bootstrap

Desde la raiz del repositorio:

```bash
cd bootstrap

tflocal init
tflocal validate
tflocal plan -out=tfplan
tflocal apply tfplan
tflocal output
```

Resultado obtenido:

```text
Apply complete! Resources: 5 added, 0 changed, 0 destroyed.
```

#### 11.2. Entorno DEV

Una vez finalizado Bootstrap:

```bash
cd ../environments/dev

tflocal init -reconfigure
tflocal validate
tflocal plan -out=tfplan
tflocal apply tfplan
tflocal output
```

Resultado obtenido:

```text
Apply complete! Resources: 17 added, 0 changed, 0 destroyed.
```

### 12. Verificaciones

#### Estado remoto

```bash
aws --endpoint-url=http://localhost:4566 \
    s3 ls s3://dataops-terraform-state/ --recursive
```

#### Tabla DynamoDB

```bash
aws --endpoint-url=http://localhost:4566 \
    dynamodb describe-table \
    --table-name dataops-terraform-locks
```

#### Gateway Endpoint

```bash
aws --endpoint-url=http://localhost:4566 \
    ec2 describe-vpc-endpoints
```

#### Subredes

```bash
aws --endpoint-url=http://localhost:4566 \
    ec2 describe-subnets
```

#### Politica IAM ETL

```bash
aws --endpoint-url=http://localhost:4566 \
    iam get-policy-version \
    --policy-arn arn:aws:iam::000000000000:policy/dataops-dev-etl-s3 \
    --version-id v1
```

#### Politica IAM Auditor

```bash
aws --endpoint-url=http://localhost:4566 \
    iam get-policy-version \
    --policy-arn arn:aws:iam::000000000000:policy/dataops-dev-audit-read \
    --version-id v1
```

### 13. Resultados y evidencias

| Componente | Recursos creados |
|---|---:|
| Bootstrap | 5 |
| Network | 7 |
| IAM | 6 |
| S3 Datos | 4 |
| Total | 22 |

Las salidas reales de los comandos de Terraform y AWS CLI
se encuentran disponibles en:

[PLAN_OUTPUT.md](PLAN_OUTPUT.md)

### 14. Seguridad y control de versiones

El archivo .gitignore excluye:

- Archivos de estado de Terraform.
- Planes de ejecucion.
- Directorios de trabajo de Terraform.
- Archivos de credenciales.
- Archivos de variables locales.
- Evidencias temporales.

Los archivos de bloqueo de dependencias
.terraform.lock.hcl se conservan en el repositorio.

### 15. Observaciones tecnicas

- Se utiliza tflocal por requerimiento de la consigna.
- Se mantiene DynamoDB como mecanismo de state locking.
- Ambas herramientas o configuraciones presentan advertencias de deprecacion que no impidieron el despliegue.
- El registro MD5 de DynamoDB confirma el registro de integridad del estado remoto.
- Se verificaron las politicas IAM desplegadas.
- Las verificaciones corresponden a un entorno emulado y no a infraestructura AWS real.
- LocalStack no tiene persistencia configurada.

La configuracion Docker Compose conserva los puertos
definidos en la consigna. Se recomienda utilizarla
exclusivamente en un entorno de laboratorio confiable.

Se debe mantener LocalStack en ejecucion durante las
pruebas para evitar la perdida de los recursos emulados.


---

## Evolución del proyecto - Pre-entrega 2

La arquitectura se amplió incorporando una plataforma
de ingesta de datos en tiempo real.

### Nuevos componentes

- Kinesis Data Streams con dos shards y configuración KMS.
- Amazon Data Firehose con almacenamiento en S3.
- Rol IAM exclusivo para Firehose.
- Alarmas y registros operativos de CloudWatch.
- Productor Python con Boto3.
- Reintentos selectivos y backoff exponencial.
- Conciliación de datos.
- Pruebas unitarias automatizadas.

### Resultados de la prueba de integración

| Indicador | Resultado |
|---|---:|
| Eventos enviados | 100 |
| Eventos recuperados de S3 | 100 |
| Faltantes | 0 |
| Duplicados | 0 |
| Completitud | 100% |
| Pruebas unitarias exitosas | 4/4 |

### Documentación

[Consultar la documentación completa de la segunda entrega](docs/pre-entrega-2/README.md)

Las secciones anteriores corresponden al checkpoint original.

Durante la segunda entrega se actualizó Docker Compose
para fijar la versión de LocalStack, limitar la exposición
del puerto 4566 a localhost y configurar persistencia.

Las limitaciones observadas en dicha persistencia
se documentan en la segunda entrega.
