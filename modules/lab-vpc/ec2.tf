# Test instance with a tiny HTTP server on port 8080

resource "aws_instance" "test" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  vpc_security_group_ids = [aws_security_group.instance.id]

  metadata_options {
    http_tokens = "required"
  }

  # Tiny HTTP server on port 8080 that answers with the VPC name.
  # Optionally drops a test file (big.bin) next to it, for TCP transfer tests.
  user_data = join("", [<<-EOT
    #!/bin/bash
    mkdir -p /srv/lab
    echo "Hello from vpc-${var.name}" > /srv/lab/index.html
    cat > /etc/systemd/system/lab-http.service <<'UNIT'
    [Unit]
    Description=Lab HTTP server
    After=network.target

    [Service]
    WorkingDirectory=/srv/lab
    ExecStart=/usr/bin/python3 -m http.server 8080
    Restart=always

    [Install]
    WantedBy=multi-user.target
    UNIT
    systemctl daemon-reload
    systemctl enable --now lab-http.service
  EOT
    , var.test_file_mb > 0 ? "head -c ${var.test_file_mb}M /dev/urandom > /srv/lab/big.bin\n" : ""
  ])

  tags = {
    Name    = "${format(local.prefix, "ec2")}-test"
    Service = "ec2Instance"
    Purpose = var.purpose
  }
}
