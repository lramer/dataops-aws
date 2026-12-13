locals {
  kinesis_alarms = {
    read_throttling = {
      metric_name = "ReadProvisionedThroughputExceeded"
      description = "Solicitudes de lectura limitadas en Kinesis"
    }

    write_throttling = {
      metric_name = "WriteProvisionedThroughputExceeded"
      description = "Registros de escritura limitados en Kinesis"
    }
  }
}

resource "aws_cloudwatch_metric_alarm" "kinesis_throttling" {
  for_each = local.kinesis_alarms

  alarm_name        = "${local.name_prefix}-${each.key}"
  alarm_description = each.value.description

  namespace   = "AWS/Kinesis"
  metric_name = each.value.metric_name

  statistic           = "Sum"
  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1

  threshold           = 0
  comparison_operator = "GreaterThanThreshold"

  treat_missing_data = "notBreaching"

  dimensions = {
    StreamName = aws_kinesis_stream.this.name
  }

  tags = local.common_tags
}
