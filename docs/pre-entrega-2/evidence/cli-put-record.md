
# Prueba individual de ingesta mediante AWS CLI

## Objetivo

Verificar que Kinesis Data Streams acepta eventos
individuales mediante AWS CLI en el entorno LocalStack.

## Comando ejecutado

```bash
aws --endpoint-url=http://localhost:4566 \
  kinesis put-record \
  --stream-name dataops-dev-stream \
  --partition-key "TX-0001" \
  --data '{"transaction_id":"TX-0001","merchant_id":"COM-100","amount":15000,"currency":"ARS","event_type":"purchase"}' \
  --cli-binary-format raw-in-base64-out
```

## Resultado obtenido

```json
{
    "ShardId": "shardId-000000000000",
    "SequenceNumber": "49681109298541789879108859245270788907184652627386302466",
    "EncryptionType": "KMS"
}
```

## Interpretación del resultado

- ShardId: identifica el shard que recibió el evento.
- SequenceNumber: identificador de secuencia asignado por Kinesis.
- EncryptionType: indica la configuración de cifrado KMS.

## Conclusión

La prueba confirmó que el stream acepta eventos
individuales mediante AWS CLI.

Esta ejecución se realizó el 13 de diciembre de 2026,
antes de implementar Firehose.

El resultado corresponde a una ejecución real
en LocalStack y no a una respuesta simulada manualmente.

La configuración KMS fue reconocida por la API local,
sin certificar las garantías criptográficas de AWS real.
