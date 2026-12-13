import unittest

from unittest.mock import Mock, patch

from producer import generate_records, send_records


class TestProducer(unittest.TestCase):

    def test_unique_partition_keys(self):

        records = generate_records(100)

        keys = {
            record["PartitionKey"]
            for record in records
        }

        self.assertEqual(len(records), 100)
        self.assertEqual(len(keys), 100)

    def test_successful_batch(self):

        records = generate_records(2)

        client = Mock()

        client.put_records.return_value = {
            "FailedRecordCount": 0,
            "Records": [
                {"ShardId": "shard-0"},
                {"ShardId": "shard-1"}
            ]
        }

        result = send_records(client, records)

        self.assertEqual(
            result["successful_records"], 2
        )

        self.assertEqual(
            result["failed_records"], 0
        )

        self.assertEqual(
            result["attempts"], 1
        )

    @patch("producer.time.sleep")
    def test_selective_retry(self, mock_sleep):

        records = generate_records(2)

        client = Mock()

        client.put_records.side_effect = [
            {
                "FailedRecordCount": 1,
                "Records": [
                    {"ShardId": "shard-0"},
                    {
                        "ErrorCode":
                        "ProvisionedThroughputExceededException"
                    }
                ]
            },
            {
                "FailedRecordCount": 0,
                "Records": [
                    {"ShardId": "shard-1"}
                ]
            }
        ]

        result = send_records(client, records)

        self.assertEqual(
            result["successful_records"], 2
        )

        self.assertEqual(
            result["failed_records"], 0
        )

        self.assertEqual(
            result["attempts"], 2
        )

        second_call = (
            client.put_records.call_args_list[1]
        )

        self.assertEqual(
            second_call.kwargs["Records"],
            [records[1]]
        )

        mock_sleep.assert_called_once_with(1)

    @patch("producer.time.sleep")
    def test_retry_limit(self, mock_sleep):

        records = generate_records(1)

        client = Mock()

        client.put_records.return_value = {
            "FailedRecordCount": 1,
            "Records": [
                {"ErrorCode": "InternalFailure"}
            ]
        }

        result = send_records(client, records)

        self.assertEqual(
            result["successful_records"], 0
        )

        self.assertEqual(
            result["failed_records"], 1
        )

        self.assertEqual(
            result["attempts"], 4
        )

        self.assertEqual(
            client.put_records.call_count, 4
        )

        self.assertEqual(
            mock_sleep.call_count, 3
        )


if __name__ == "__main__":
    unittest.main()
