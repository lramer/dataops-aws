
# DataOps AWS - Pre-entrega 2

## Plataforma de ingesta de datos en tiempo real

### 1. Objetivo

Implementar una arquitectura modular de streaming mediante Terraform y LocalStack, reutilizando la infraestructura base desarrollada en la primera entrega.

La solución contempla la generación, ingesta, almacenamiento, observabilidad y conciliación de eventos comerciales ficticios.

### 2. Arquitectura

```mermaid
flowchart TD
    ENG[Data Engineer] --> TF[Terraform Local]
    PY[Productor Python - Boto3]

    subgraph LS[LocalStack - us-east-1]
        subgraph BOOT[Bootstrap]
            STATE[S3 - Terraform State]
            LOCK[DynamoDB - State Locking]
        end

        subgraph DEV[Entorno DEV]
            NET[VPC privada y S3 Gateway Endpoint]

            subgraph KDS[Kinesis Data Streams - KMS]
                S0[Shard 0]
                S1[Shard 1]
            end

            FH[Data Firehose - 5 MB / 60 s]
            IAM[IAM - Firehose Role]
            DATA[S3 - dataops-dev-data]
            CW[CloudWatch - Alarmas y Logs]

            S0 --> FH
            S1 --> FH
            IAM -. Permisos .-> FH
            FH --> DATA
            KDS -. Metricas .-> CW
            FH -. Logs .-> CW
            NET -. Acceso privado a S3 .-> DATA
        end
    end

    TF --> STATE
    TF --> LOCK
    TF -. Aprovisionamiento .-> DEV
    PY --> S0
    PY --> S1
    DATA --> REC[Conciliacion Python]
```

La VPC corresponde a la infraestructura base. Kinesis y Firehose son servicios regionales administrados, no recursos desplegados dentro de las subredes privadas.

### 3. Tecnologías utilizadas

| Tecnología | Versión |
|---|---|
| Terraform | 1.17.2 |
| AWS Provider | 6.73.0 |
| LocalStack | 2026.11.1 |
| Terraform Local | 0.27.0 |
| Python | 3.14.4 |
| Boto3 | 1.44.13 |
| Docker | 29.9.3 |
| Docker Compose | 5.7.0 |
| AWS CLI | 2.42.1 |

### 4. Estructura del proyecto

```text
dataops-aws/
├── bootstrap/
├── environments/
│   └── dev/
├── modules/
│   ├── network/
│   ├── iam/
│   └── kinesis/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       ├── iam.tf
│       ├── firehose.tf
│       ├── logging.tf
│       └── cloudwatch.tf
├── scripts/
│   ├── aws_client.py
│   ├── producer.py
│   └── reconcile.py
├── tests/
│   └── test_producer.py
├── docs/
│   └── pre-entrega-2/
│       ├── README.md
│       └── evidence/
├── docker-compose.yml
├── requirements.txt
└── README.md
```

### 5. Configuración de Kinesis

| Parámetro | Valor |
|---|---|
| Stream | dataops-dev-stream |
| Modo | PROVISIONED |
| Shards | 2 |
| Retención | 24 horas |
| Cifrado | KMS |
| Clave | alias/aws/kinesis |
| Región | us-east-1 |

Se seleccionan dos shards para contemplar una capacidad teórica de escritura de hasta 2 MB/s, considerando 1 MB/s por shard y una distribución adecuada de las claves.

La capacidad teórica no constituye una prueba de rendimiento.

Los nombres y etiquetas de los recursos se generan dinámicamente a partir de las variables del proyecto y del entorno.

### 6. Configuración de Firehose

| Parámetro | Valor |
|---|---|
| Delivery Stream | dataops-dev-firehose |
| Origen | Kinesis Data Streams |
| Destino | S3 |
| Bucket | dataops-dev-data |
| Buffer | 5 MB |
| Intervalo | 60 segundos |
| Compresión | UNCOMPRESSED |
| Prefijo de datos | ingesta/ |
| Prefijo de errores | errores/ |
| Formato de datos | NDJSON |

El prefijo de destino incorpora expresiones temporales de Firehose para organizar los archivos por fecha y hora.

```text
ingesta/year=!{timestamp:yyyy}/month=!{timestamp:MM}/day=!{timestamp:dd}/hour=!{timestamp:HH}/
```

Se reutiliza el bucket de datos implementado en la primera entrega.

### 7. Seguridad y gobernanza

Se reutiliza el backend remoto S3 y DynamoDB implementado en la primera entrega.

Firehose dispone de un rol IAM exclusivo, con permisos para:

- Consumir el Kinesis Data Stream.
- Consultar los atributos necesarios del bucket S3.
- Escribir objetos en los prefijos autorizados.
- Registrar eventos operativos en CloudWatch Logs.

La política de confianza permite que el servicio Firehose asuma el rol.

Se mantiene la configuración de cifrado y bloqueo de acceso público de los buckets.

No se utilizan credenciales de AWS real.

### 8. Observabilidad

Se implementan dos alarmas de CloudWatch:

| Métrica | Objetivo |
|---|---|
| ReadProvisionedThroughputExceeded | Detectar limitaciones de lectura |
| WriteProvisionedThroughputExceeded | Detectar limitaciones de escritura |

Ambas alarmas utilizan:

- Namespace: AWS/Kinesis.
- Estadística: Sum.
- Período: 60 segundos.
- Umbral: mayor que cero.
- Dimensión: StreamName.
- Tratamiento de datos faltantes: notBreaching.

También se configura un Log Group y un Log Stream para los registros operativos de Firehose, con una retención de siete días.

Las métricas de Kinesis no estuvieron disponibles durante la prueba local. Por este motivo, la distribución de eventos se obtuvo de los ShardId devueltos por PutRecords.

El estado OK de las alarmas no demuestra ausencia de throttling cuando no existen métricas disponibles.

### 9. Productor Python

El productor genera transacciones comerciales ficticias y utiliza UUID como Partition Key.

Cada evento contiene:

- transaction_id
- merchant_id
- amount
- currency
- event_type
- event_timestamp

El productor implementa:

- Envío de 100 registros mediante PutRecords.
- Reintentos selectivos para errores recuperables.
- Backoff exponencial.
- Límite de cuatro intentos de aplicación por registro.
- Registro de identificadores aceptados y fallidos.
- Medición de distribución por shard.
- Generación de evidencias JSON.

Los identificadores se conservan durante los reintentos para facilitar una futura deduplicación.

### 10. Resultados de ingesta

Fecha de ejecución: 13 de diciembre de 2026.

#### Distribución real por shard

| Shard | Registros | Porcentaje |
|---|---:|---:|
| shardId-000000000000 | 61 | 61% |
| shardId-000000000001 | 39 | 39% |
| Total | 100 | 100% |

#### Indicadores de ejecución

| Indicador | Resultado |
|---|---:|
| Registros generados | 100 |
| Partition Keys únicas | 100 |
| Registros aceptados | 100 |
| Registros fallidos | 0 |
| Intentos del lote | 1 |
| Tasa de aceptación | 100% |

La distribución no es exactamente uniforme debido a la naturaleza probabilística de las claves generadas.

El resultado demuestra utilización de ambos shards, pero no constituye una prueba de saturación o capacidad.

### 11. Conciliación y calidad de datos

El script reconcile.py recupera los objetos almacenados en S3 y compara los identificadores de transacción con los registros aceptados por Kinesis.

| Indicador | Resultado |
|---|---:|
| Registros esperados | 100 |
| Registros únicos encontrados | 100 |
| Faltantes | 0 |
| Duplicados | 0 |
| JSON inválidos | 0 |
| Errores de estructura | 0 |
| Completitud | 100% |

Se inspeccionaron tres archivos S3.

Dos archivos contenían los 100 eventos del lote y el tercero contenía un evento correspondiente a una prueba anterior.

| Archivo | Eventos del lote | Tamaño en bytes |
|---|---:|---:|
| Archivo de ingesta 1 | 61 | 12316 |
| Archivo de ingesta 2 | 39 | 7876 |
| Total | 100 | 20192 |

La validación de estructura comprueba la presencia de los campos requeridos, no todas las reglas de negocio.

### 12. Pruebas unitarias

Se implementaron cuatro pruebas mediante unittest y Mock.

| Prueba | Resultado |
|---|---|
| Generación de Partition Keys únicas | PASS |
| Envío exitoso de un lote | PASS |
| Reintento selectivo | PASS |
| Límite máximo de reintentos | PASS |

Resultado: cuatro pruebas exitosas.

Las pruebas unitarias no requieren servicios AWS activos. Los errores utilizados para verificar los reintentos fueron simulados.

### 13. Reproducción del laboratorio

Consultar primero los requisitos y la preparación del entorno descriptos en el [README de la primera entrega](../../README.md).

Utilizar la rama:

```bash
git checkout feature/ingesta-kinesis
```

Desde la raíz del repositorio y con el entorno virtual activo:

```bash
python -m pip install terraform-local==0.27.0
python -m pip install -r requirements.txt
```

Configurar el token de LocalStack según las instrucciones de la primera entrega.

Configurar las credenciales ficticias:

```bash
unset AWS_SESSION_TOKEN AWS_PROFILE
export AWS_ACCESS_KEY_ID=test
export AWS_SECRET_ACCESS_KEY=test
export AWS_DEFAULT_REGION=us-east-1
```

Iniciar exclusivamente LocalStack:

```bash
docker compose up -d localstack
```

Verificar que el servicio se encuentre disponible:

```bash
curl -s http://localhost:4566/_localstack/health
```

En un laboratorio nuevo, desplegar Bootstrap:

```bash
cd bootstrap
tflocal init
tflocal validate
tflocal plan -out=tfplan
tflocal apply tfplan
```

Desplegar DEV:

```bash
cd ../environments/dev
tflocal init -reconfigure
tflocal validate
tflocal plan -out=tfplan
tflocal apply tfplan
```

Volver a la raíz del repositorio:

```bash
cd ../..
```

Ejecutar el productor:

```bash
python scripts/producer.py
```

Esperar la entrega de Firehose:

```bash
sleep 90
```

Verificar los archivos en S3:

```bash
aws --endpoint-url=http://localhost:4566 \
  s3 ls s3://dataops-dev-data/ingesta/ \
  --recursive
```

Si la entrega todavía no se completó, esperar y volver a consultar.

Ejecutar la conciliación utilizando la ruta de evidencia informada por el productor:

```bash
python scripts/reconcile.py \
  .evidence-tmp/producer-ID-DE-EJECUCION.json
```

Reemplazar ID-DE-EJECUCION por el identificador real.

Ejecutar las pruebas unitarias:

```bash
PYTHONPATH=scripts python -m unittest discover -s tests -v
```

Los resultados de distribución pueden variar entre ejecuciones.

### 14. Inventario de infraestructura

| Componente | Recursos |
|---|---:|
| Bootstrap | 5 |
| Network | 7 |
| IAM Core | 6 |
| S3 Datos | 4 |
| Módulo Kinesis | 8 |
| Total | 30 |

Las validaciones finales de Terraform finalizaron correctamente y los planes no detectaron cambios pendientes.

### 15. Evidencias

- [Configuración de Kinesis](evidence/kinesis-stream.json)
- [Shards](evidence/kinesis-shards.json)
- [Configuración de Firehose](evidence/firehose-description.json)
- [Alarmas CloudWatch](evidence/cloudwatch-alarms.json)
- [Métricas disponibles](evidence/kinesis-metrics.json)
- [Resultado del productor](evidence/producer-summary.json)
- [Archivos generados en S3](evidence/s3-delivery.txt)
- [Evento de ejemplo](evidence/sample-event.json)
- [Conciliación](evidence/reconciliation-summary.json)
- [Pruebas unitarias](evidence/unit-tests.txt)
- [Prueba individual AWS CLI](evidence/cli-put-record.md)

### 16. Limitaciones del entorno local

- La persistencia de LocalStack fue configurada, pero se observó pérdida de recursos tras reinicios.
- Se realizaron respaldos del state fuera del repositorio.
- Se recomienda mantener LocalStack activo durante las pruebas.
- Las expresiones temporales del prefijo Firehose se conservaron literalmente en las rutas observadas.
- Las métricas de Kinesis no estuvieron disponibles durante la ejecución local.
- La configuración KMS fue verificada mediante la API, sin certificar las garantías criptográficas de AWS real.
- La configuración IAM fue desplegada, pero no se certificó su aplicación efectiva en AWS real.
- Se mantiene tflocal y DynamoDB locking por requerimiento de la consigna, pese a sus advertencias de deprecación.
- No se realizaron pruebas de carga ni de rendimiento.
- La conciliación corresponde al lote evaluado y no garantiza una semántica exactly-once.

### 17. Conclusiones

Se implementó una arquitectura modular de ingesta de datos en tiempo real mediante Infrastructure as Code.

La prueba de integración permitió verificar el recorrido de 100 eventos desde el productor hasta S3, obteniendo una completitud del 100% para el lote evaluado.

La solución incorpora mecanismos de seguridad, observabilidad, recuperación ante fallos y calidad de datos.

La infraestructura queda preparada para futuras ampliaciones de procesamiento y almacenamiento analítico.
