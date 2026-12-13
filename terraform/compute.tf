
# Get the latest Amazon Linux 2023 AMI

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# EC2 Launch Template

resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_name}-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = "t3.micro"

  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]


  user_data = base64encode(<<-EOF
    #!/bin/bash
    set -e

    # Update system packages
    dnf update -y

    # Install Nginx
    dnf install -y nginx

    # Enable and start Nginx
    systemctl enable nginx
    systemctl start nginx

    # Create website homepage
    echo "<h1>Production Ready AWS Terraform Project</h1>" > /usr/share/nginx/html/index.html

    # Install and start SSM Agent
    dnf install -y amazon-ssm-agent
    systemctl enable amazon-ssm-agent
    systemctl start amazon-ssm-agent

    # Install CloudWatch Agent
    dnf install -y amazon-cloudwatch-agent

    # Create CloudWatch Agent configuration
    cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json <<'CWCONFIG'
    {
      "logs": {
        "logs_collected": {
          "files": {
            "collect_list": [
              {
                "file_path": "/var/log/messages",
                "log_group_name": "/aws/ec2/production-project/system",
                "log_stream_name": "{instance_id}"
              },
              {
                "file_path": "/var/log/nginx/access.log",
                "log_group_name": "/aws/ec2/production-project/nginx",
                "log_stream_name": "{instance_id}-access"
              },
              {
                "file_path": "/var/log/nginx/error.log",
                "log_group_name": "/aws/ec2/production-project/nginx",
                "log_stream_name": "{instance_id}-error"
              }
            ]
          }
        }
      }
    }
    CWCONFIG

    # Start CloudWatch Agent
    /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
      -a fetch-config \
      -m ec2 \
      -c file:/opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json \
      -s

  EOF
  )
  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${var.project_name}-app-server"
    }
  }

  monitoring {
    enabled = true
  }
}