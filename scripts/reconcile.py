import argparse
import json

from collections import Counter
from pathlib import Path

from aws_client import get_client


BUCKET_NAME = "dataops-dev-data"
PREFIX = "ingesta/"

REQUIRED_FIELDS = {
    "transaction_id",
    "merchant_id",
    "amount",
    "currency",
    "event_type",
    "event_timestamp"
}


def main():

    parser = argparse.ArgumentParser(
        description="Conciliacion Kinesis-S3"
    )

    parser.add_argument(
        "evidence_file",
        type=Path
    )

    args = parser.parse_args()

    evidence = json.loads(
        args.evidence_file.read_text(
            encoding="utf-8"
        )
    )

    expected = set(
        evidence["accepted_transaction_ids"]
    )

    if not expected:
        raise RuntimeError(
            "No existen registros aceptados"
        )

    s3 = get_client("s3")

    paginator = s3.get_paginator(
        "list_objects_v2"
    )

    received = Counter()
    invalid_json = 0
    invalid_schema = 0
    other_records = 0
    files_read = 0
    file_details = []

    for page in paginator.paginate(
        Bucket=BUCKET_NAME,
        Prefix=PREFIX
    ):

        for obj in page.get("Contents", []):

            key = obj["Key"]

            response = s3.get_object(
                Bucket=BUCKET_NAME,
                Key=key
            )

            content = response["Body"].read()
            lines = content.decode("utf-8").splitlines()

            files_read += 1
            matched_in_file = 0

            for line in lines:

                if not line.strip():
                    continue

                try:
                    event = json.loads(line)

                except json.JSONDecodeError:
                    invalid_json += 1
                    continue

                if not isinstance(event, dict):
                    invalid_schema += 1
                    continue

                transaction_id = event.get(
                    "transaction_id"
                )

                if not isinstance(transaction_id, str):
                    invalid_schema += 1
                    continue

                if transaction_id not in expected:
                    other_records += 1
                    continue

                if not REQUIRED_FIELDS.issubset(event):
                    invalid_schema += 1
                    continue

                received[transaction_id] += 1
                matched_in_file += 1

            file_details.append({
                "key": key,
                "size_bytes": obj["Size"],
                "matched_records": matched_in_file
            })

    received_ids = set(received)

    matched = expected & received_ids
    missing = expected - received_ids

    duplicates = {
        transaction_id: count
        for transaction_id, count in received.items()
        if count > 1
    }

    completeness = (
        len(matched) / len(expected) * 100
    )

    summary = {
        "execution_id": evidence["execution_id"],
        "expected_records": len(expected),
        "matched_unique_records": len(matched),
        "missing_records": len(missing),
        "duplicate_ids": len(duplicates),
        "duplicate_extra_records": sum(
            count - 1
            for count in duplicates.values()
        ),
        "invalid_json": invalid_json,
        "invalid_schema": invalid_schema,
        "other_records": other_records,
        "files_read": files_read,
        "completeness_percentage": completeness,
        "missing_transaction_ids": sorted(missing),
        "duplicates": duplicates,
        "file_details": file_details
    }

    print("\n--- CONCILIACION KINESIS - S3 ---")

    for key, value in summary.items():

        if key not in {
            "missing_transaction_ids",
            "duplicates",
            "file_details"
        }:
            print(f"{key}: {value}")

    print("\nRegistros del lote por archivo:")

    for detail in file_details:
        print(
            f"{detail['matched_records']} registros | "
            f"{detail['size_bytes']} bytes | "
            f"{detail['key'].split('/')[-1]}"
        )

    output_file = (
        args.evidence_file.parent
        / f"reconciliation-{evidence['execution_id']}.json"
    )

    output_file.write_text(
        json.dumps(summary, indent=4),
        encoding="utf-8"
    )

    print(f"\nEvidencia: {output_file}")

    if (
        missing
        or duplicates
        or invalid_json
        or invalid_schema
    ):
        raise SystemExit(1)

    print("\nCONCILIACION EXITOSA")


if __name__ == "__main__":
    main()
