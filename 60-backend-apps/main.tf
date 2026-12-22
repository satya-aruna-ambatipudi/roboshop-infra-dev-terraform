resource "aws_instance" "backend_component" {
  for_each               = var.backend_components
  ami                    = local.ami_id
  instance_type          = var.instance_type
  subnet_id              = local.private_subnet_id
  vpc_security_group_ids = [local.component_sg_ids[each.key]]
 # iam_instance_profile   = each.value == 1 ? aws_iam_instance_profile.db_profile[each.key].name : null
  # aws_iam_instance_profile.db_profile.name

  tags = merge(
    local.common_tags,
    {
      Name = "${ local.common_name }-${ each.key }"
    }
  )
}

resource "terraform_data" "bootstrap" {
  for_each = var.backend_components

  # Stores the instance ID and exposes it as .output once provisioners finish
  # Create implicit dependency for each item instead of explicit depends-on
  input = aws_instance.backend_component[each.key].id

  triggers_replace = [
    aws_instance.backend_component[each.key].id,
  ]

  connection {
    type     = "ssh"
    user     = "ec2-user"
    password = "DevOps321"
    host     = aws_instance.backend_component[each.key].private_ip
  }

  provisioner "file" {
    source      = "${path.module}/bootstrap.sh"
    destination = "/tmp/bootstrap.sh"

  }
  provisioner "remote-exec" {
    inline = [
      "chmod +x /tmp/bootstrap.sh",
      "sudo sh /tmp/bootstrap.sh ${each.key} ${var.environment} ${each.value}"
    ]
  }

}

resource "aws_ec2_instance_state" "backend_stop" {
  for_each = var.backend_components
/*   
  Replaced  the below code to avoid explicit depends on
  instance_id = aws_instance.backend_component[each.key].id
  state       = "stopped"
  depends_on = [ terraform_data.bootstrap] */
 
 # Implicitly waits ONLY for this specific key's bootstrap provisioner to finish
 
  instance_id = terraform_data.bootstrap[each.key].output
  state = "stopped"

}

resource "aws_ami_from_instance" "ami" {
  for_each = var.backend_components
  name = "${local.common_name}-${each.key}-${each.value}-${aws_instance.backend_component[each.key].id}" # roboshop-dev-version-instance_id

/*
  Replaced the below two lines to avoid explicit depends on and avoid waiting for other components.

  source_instance_id = aws_instance.backend_component[each.key].id
  depends_on = [ aws_ec2_instance_state.backend_stop ] */

  source_instance_id = aws_ec2_instance_state.backend_stop[each.key].instance_id

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_name}-${each.key}-${each.value}-${aws_instance.backend_component[each.key].id}" 
    }
  )
}

resource "aws_launch_template" "launch_template" {
  for_each = var.backend_components
  name = "${local.common_name}-${each.key}"
  image_id = aws_ami_from_instance.ami[each.key].id
  instance_initiated_shutdown_behavior = "terminate"
  instance_type = "t3.micro"
  vpc_security_group_ids = [local.component_sg_ids[each.key]]
  update_default_version = true

  tag_specifications {
    resource_type = "instance"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_name}-${each.key}" 
    }
  )
  }

  tag_specifications {
  resource_type = "volume"

  tags = merge(
    local.common_tags,
    {
      Name = "${local.common_name}-${each.key}" 
    }
  )
  }
}

resource "aws_lb_target_group" "backend_app" {
  for_each = var.backend_components
  name        = "${local.common_name}-${each.key}" 
  target_type = "instance"
  port        = 8080
  protocol    = "HTTP"
  vpc_id      = local.vpc_id
  deregistration_delay = 10

  health_check {
    healthy_threshold = 2
    interval = 10
    matcher = "200-299"
    path = "/health"
    port = 8080
    protocol = "HTTP"
    timeout = 5
    unhealthy_threshold = 2
  }
}

resource "aws_autoscaling_group" "backend" {
  for_each = var.backend_components
  name                      = "${local.common_name}-${each.key}"
  max_size                  = 5
  min_size                  = 1
  health_check_grace_period = 120
  health_check_type         = "ELB"
  desired_capacity          = 4
  force_delete              = true
  
  launch_template {
    id = aws_launch_template.launch_template[each.key].id
    version = "$Latest"
  }
  vpc_zone_identifier       = local.private_subnet_ids

  target_group_arns = [aws_lb_target_group.backend_app[each.key].arn]

  instance_refresh {
    strategy = "Rolling"
    preferences {
      min_healthy_percentage = 50
    }
    triggers = ["launch_template"]
  }

  dynamic "tag" {
    for_each = merge(
      local.common_tags,
      {
        Name = "${local.common_name}-${each.key}"
      }
    )
    content {
      key = tag.key
      value = tag.value
      propagate_at_launch = true
    }
  }

  timeouts {
    delete = "15m"
  }
}

resource "aws_autoscaling_policy" "backend" {
  for_each = var.backend_components
  name                   = "${local.common_name}-${each.key}"
  autoscaling_group_name = aws_autoscaling_group.backend[each.key].name
  policy_type = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
    target_value = 40.0
  }
  
}

resource "aws_lb_listener_rule" "host_based_weighted_routing" {
  for_each = var.backend_components

  listener_arn = local.backend_alb_listener_arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend_app[each.key].arn
  }

  condition {
    host_header {
      values = ["${each.key}.backend-alb-${var.environment}.${local.domain_name}"]
    }
  }
}

/* resource "terraform_data" "delete_instance" {
  for_each = var.backend_components

  # Stores the instance ID and exposes it as .output once provisioners finish
  # Create implicit dependency for each item instead of explicit depends-on
  #input = aws_instance.backend_component[each.key].id

  triggers_replace = [
    aws_instance.backend_component[each.key].id,
  ]

 # depends_on = [aws_autoscaling_policy.backend]

  provisioner "local-exec" {
   command = "aws ec2 terminate-instances --instance-ids ${aws_instance.backend_component[each.key].id}"
  }

} */

resource "terraform_data" "delete_instance" {
  for_each = var.backend_components

  input = {
    instance_id = aws_instance.backend_component[each.key].id
    policy_arn  = aws_autoscaling_policy.backend[each.key].arn # Creates an implicit per-key dependency
  }

  provisioner "local-exec" {
    command = "aws ec2 terminate-instances --instance-ids ${self.input.instance_id}"
  }
}