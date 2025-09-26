# SNS Topic
resource "aws_sns_topic" "asg_events" {
  name = var.sns_topic_name
}

# SNS Subscription (email)
resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.asg_events.arn
  protocol  = "email"
  endpoint  = var.email
  }

# CloudWatch Event Rule (for AutoScaling instance events)
resource "aws_cloudwatch_event_rule" "asg_rule" {
  name        = var.sns_topic_name
  description = "Capture ASG Terminate/Launch Events"
  event_pattern = <<EOF
{
  "source": ["aws.autoscaling"],
  "detail-type": [
    "EC2 Instance Launch Successful",
    "EC2 Instance Terminate Successful"
  ]
}
EOF
}

# CloudWatch Event Target -> send to SNS
resource "aws_cloudwatch_event_target" "asg_to_sns" {
  rule      = aws_cloudwatch_event_rule.asg_rule.name
  target_id = "send-to-sns"
  arn       = aws_sns_topic.asg_events.arn
}

