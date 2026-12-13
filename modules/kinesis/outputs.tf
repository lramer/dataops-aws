output "stream_name" {
  description = "Nombre del Kinesis Data Stream"
  value       = aws_kinesis_stream.this.name
}

output "stream_arn" {
  description = "ARN del Kinesis Data Stream"
  value       = aws_kinesis_stream.this.arn
}

output "shard_count" {
  description = "Cantidad de shards configurados"
  value       = aws_kinesis_stream.this.shard_count
}

output "firehose_role_arn" {
  description = "ARN del rol IAM utilizado por Firehose"
  value       = aws_iam_role.firehose.arn
}

output "firehose_name" {
  description = "Nombre del Delivery Stream"
  value       = aws_kinesis_firehose_delivery_stream.this.name
}

output "firehose_arn" {
  description = "ARN del Delivery Stream"
  value       = aws_kinesis_firehose_delivery_stream.this.arn
}

output "cloudwatch_alarm_names" {
  description = "Nombres de las alarmas de monitoreo de Kinesis"

  value = {
    for key, alarm in aws_cloudwatch_metric_alarm.kinesis_throttling :
    key => alarm.alarm_name
  }
}
