## Launch Template and Security Group

resource "aws_launch_template" "launch_template" {
  name          = "aws-launch-template"
  image_id      = "ami-0a716d3f3b16d290c"
  instance_type = "t3.micro"

  network_interfaces {
    security_groups = [var.target_asgsecurity_group_asg_id] # Attach the ASG security group from var that came from network module
  }

  user_data = filebase64("${path.module}/user_data.sh") # Base64-encoded user data script 

  tags = {
    Name = "asg-ec2-template"
  }
}


resource "aws_autoscaling_group" "auto_scaling_group" {
  desired_capacity      = 3
  max_size              = 4
  min_size              = 2
  vpc_zone_identifier   = var.subnets
  target_group_arns     = [aws_lb_target_group.tg.arn] # Attach to the target group
  force_delete          = true # Allow deletion of ASG even if it has instances to avoid taking too long during destroy
  name = "ec2-asg"

  launch_template {
    id      = aws_launch_template.launch_template.id
    version = aws_launch_template.launch_template.latest_version
  }
}

#-----------------------------------------------------------
# Application Load Balancer
resource "aws_lb" "alb" {
  name               = "app-load-balancer"
  internal           = false # internet-facing external
  load_balancer_type = "application" # application layer 7
  security_groups    = [var.target_asgsecurity_group_alb_id] # Attach the ALB security group from var that came from network module
  subnets            = var.subnets

  tags = {
    Name = "app-load-balancer"
  }
  enable_deletion_protection = false      # true in production as do not want to delete by mistake
}

# Create a target group to route requests of the ALB to the instances in the ASG
resource "aws_lb_target_group" "tg" {
  name     = "app-target-group"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/"           # root path
    protocol            = "HTTP"        # health check protocol
    matcher             = "200-399"     # expected response codes
    interval            = 30            # time between checks
    timeout             = 5             # time to wait for a response
    healthy_threshold   = 2             # consecutive successes
    unhealthy_threshold = 2             # consecutive failures
  }

  tags = {
    Name = "app-target-group"
  }
}

# Create a listener for the ALB to listen for incoming traffic on port 80 and forward it to the target group
resource "aws_lb_listener" "listener" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg.arn # forward to target group
  }
}

# Attach the Auto Scaling Group to the Target Group
resource "aws_autoscaling_attachment" "asg_attachment" {
  autoscaling_group_name = aws_autoscaling_group.auto_scaling_group.name
  lb_target_group_arn    = aws_lb_target_group.tg.arn
}