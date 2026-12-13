import json
import random
import time

from collections import Counter
from datetime import datetime, timezone
from pathlib import Path
from uuid import uuid4

from aws_client import get_client


STREAM_NAME = "dataops-dev-stream"
TOTAL_RECORDS = 100
MAX_ATTEMPTS = 4

RETRYABLE_ERRORS = {
    "ProvisionedThroughputExceededException",
    "InternalFailure"
}

EVIDENCE_DIR = (
    Path(__file__).resolve().parents[1]
    / ".evidence-tmp"
)


def generate_transaction() -> dict:
    """Genera una transaccion comercial ficticia."""

    return {
        "transaction_id": str(uuid4()),
        "merchant_id": f"COM-{random.randint(100, 110)}",
        "amount": random.randint(1000, 100000),
        "currency": "ARS",
        "event_type": "purchase",
        "event_timestamp": datetime.now(
            timezone.utc
        ).isoformat()
    }


def generate_records(quantity: int) -> list:
    """Genera registros compatibles con Kinesis."""

    records = []

    for _ in range(quantity):
        transaction = generate_transaction()

        records.append({
            "Data": (
                json.dumps(transaction) + "\n"
            ).encode("utf-8"),
            "PartitionKey": transaction["transaction_id"]
        })

    return records


def send_records(client, records: list) -> dict:
    """Envia registros y reintenta fallos recuperables."""

    pending = records.copy()
    distribution = Counter()
    errors = Counter()
    accepted_ids = []
    failed_ids = []
    attempts = 0

    while pending and attempts < MAX_ATTEMPTS:

        attempts += 1

        print(
            f"Intento {attempts}: "
            f"enviando {len(pending)} registros"
        )

        response = client.put_records(
            StreamName=STREAM_NAME,
            Records=pending
        )

        results = response["Records"]

        if len(results) != len(pending):
            raise RuntimeError(
                "Cantidad inesperada de resultados"
            )

        retry_records = []

        for record, result in zip(pending, results):

            if "ErrorCode" in result:

                error_code = result["ErrorCode"]
                errors[error_code] += 1

                if error_code in RETRYABLE_ERRORS:
                    retry_records.append(record)
                else:
                    failed_ids.append(
                        record["PartitionKey"]
                    )

            else:

                shard_id = result["ShardId"]
                distribution[shard_id] += 1

                accepted_ids.append(
                    record["PartitionKey"]
                )

        print(
            "Fallos informados por Kinesis:",
            response["FailedRecordCount"]
        )

        pending = retry_records

        if pending and attempts < MAX_ATTEMPTS:

            delay = 2 ** (attempts - 1)

            print(
                f"Reintentando {len(pending)} registros "
                f"en {delay} segundos"
            )

            time.sleep(delay)

    failed_ids.extend(
        record["PartitionKey"]
        for record in pending
    )

    return {
        "attempts": attempts,
        "successful_records": len(accepted_ids),
        "failed_records": len(failed_ids),
        "shard_distribution": dict(distribution),
        "errors_by_code": dict(errors),
        "accepted_transaction_ids": accepted_ids,
        "failed_transaction_ids": failed_ids
    }


def main():

    client = get_client("kinesis")

    stream = client.describe_stream_summary(
        StreamName=STREAM_NAME
    )["StreamDescriptionSummary"]

    if stream["StreamStatus"] != "ACTIVE":
        raise RuntimeError("El stream no esta activo")

    records = generate_records(TOTAL_RECORDS)

    unique_keys = len({
        record["PartitionKey"]
        for record in records
    })

    print(f"Stream: {STREAM_NAME}")
    print(f"Registros generados: {len(records)}")
    print(f"Partition Keys unicas: {unique_keys}")

    result = send_records(client, records)

    successful = result["successful_records"]
    failed = result["failed_records"]

    print("\n--- RESUMEN DE INGESTA ---")

    print(f"Generados: {len(records)}")
    print(f"Exitosos: {successful}")
    print(f"Fallidos: {failed}")
    print(f"Intentos: {result['attempts']}")

    print("\nDistribucion por shard:")

    for shard, count in sorted(
        result["shard_distribution"].items()
    ):

        percentage = (
            count / successful * 100
            if successful else 0
        )

        print(
            f"{shard}: {count} registros "
            f"({percentage:.2f}%)"
        )

    summary = {
        "execution_id": str(uuid4()),
        "execution_timestamp": datetime.now(
            timezone.utc
        ).isoformat(),
        "stream_name": STREAM_NAME,
        "generated_records": len(records),
        "unique_partition_keys": unique_keys,
        **result
    }

    EVIDENCE_DIR.mkdir(
        parents=True,
        exist_ok=True
    )

    evidence_file = (
        EVIDENCE_DIR
        / f"producer-{summary['execution_id']}.json"
    )

    evidence_file.write_text(
        json.dumps(summary, indent=4),
        encoding="utf-8"
    )

    print(f"\nEvidencia guardada en: {evidence_file}")

    if successful + failed != len(records):
        raise RuntimeError(
            "Error de conciliacion de registros"
        )

    if failed:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
