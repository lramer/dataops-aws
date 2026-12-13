import boto3
from botocore.config import Config


LOCALSTACK_ENDPOINT = "http://localhost:4566"
AWS_REGION = "us-east-1"


def get_client(service_name: str):
    """Crea un cliente Boto3 para el laboratorio LocalStack."""

    return boto3.client(
        service_name,
        endpoint_url=LOCALSTACK_ENDPOINT,
        region_name=AWS_REGION,
        aws_access_key_id="test",
        aws_secret_access_key="test",
        config=Config(
            connect_timeout=5,
            read_timeout=30,
            retries={
                "max_attempts": 3,
                "mode": "standard"
            }
        )
    )
