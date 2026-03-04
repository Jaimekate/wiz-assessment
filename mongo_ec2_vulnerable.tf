# ========================================
# INTENTIONALLY VULNERABLE CONFIGURATION
# FOR SECURITY TESTING/AUDIT PURPOSES ONLY
# Account ID: 053414412653
# ========================================

data "aws_ami" "al2_outdated" {
  most_recent = false
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }

  name_regex = "^amzn2-ami-hvm-2023\\.0\\.[0-9]+-x86_64-gp2$"
}

resource "tls_private_key" "mongo_vulnerable" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "aws_key_pair" "mongo_vulnerable" {
  key_name   = "${var.name}-mongo-key"
  public_key = tls_private_key.mongo_vulnerable.public_key_openssh

  tags = {
    Name      = "${var.name}-mongo-key"
    AccountId = var.aws_account_id
  }
}

resource "aws_cloudwatch_log_group" "mongo_ec2_vulnerable" {
  name              = "/aws/ec2/${var.name}-mongo"
  retention_in_days = 7

  tags = {
    Name      = "${var.name}-mongo-logs"
    AccountId = var.aws_account_id
  }
}

resource "aws_iam_role" "mongo_ec2_vulnerable" {
  name = "${var.name}-mongo-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
    }]
  })

  tags = {
    Name      = "${var.name}-mongo-ec2-role"
    AccountId = var.aws_account_id
  }
}

resource "aws_iam_role_policy" "mongo_ec2_vulnerable_full_access" {
  name = "${var.name}-mongo-overly-permissive-policy"
  role = aws_iam_role.mongo_ec2_vulnerable.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "FullEC2Access"; Effect = "Allow"; Action = ["ec2:*"]; Resource = "*" },
      { Sid = "FullIAMAccess"; Effect = "Allow"; Action = ["iam:*"]; Resource = "*" },
      { Sid = "FullS3Access"; Effect = "Allow"; Action = ["s3:*"]; Resource = "*" },
      { Sid = "FullSecretsManagerAccess"; Effect = "Allow"; Action = ["secretsmanager:*"]; Resource = "*" },
      { Sid = "FullEKSAccess"; Effect = "Allow"; Action = ["eks:*"]; Resource = "*" },
      { Sid = "FullRDSAccess"; Effect = "Allow"; Action = ["rds:*"]; Resource = "*" },
      { Sid = "FullKMSAccess"; Effect = "Allow"; Action = ["kms:*"]; Resource = "*" },
      { Sid = "PassRoleAnywhere"; Effect = "Allow"; Action = ["iam:PassRole"]; Resource = "*" },
      { Sid = "CloudWatchFullAccess"; Effect = "Allow"; Action = ["logs:*", "cloudwatch:*"]; Resource = "*" }
    ]
  })
}

resource "aws_iam_instance_profile" "mongo_ec2_vulnerable" {
  name = "${var.name}-mongo-ec2-profile"
  role = aws_iam_role.mongo_ec2_vulnerable.name
}

resource "aws_security_group" "mongo_vulnerable" {
  name_prefix = "${var.name}-mongo-sg-"
  description = "MongoDB security group - INTENTIONALLY VULNERABLE"
  vpc_id      = module.vpc.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "VULNERABLE: SSH open to entire internet"
  }

  ingress {
    from_port   = 27017
    to_port     = 27017
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "VULNERABLE: MongoDB open to entire internet"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name        = "${var.name}-mongo-sg"
    Environment = var.environment
    AccountId   = var.aws_account_id
  }
}

resource "aws_instance" "mongo_vulnerable" {
  ami                    = data.aws_ami.al2_outdated.id
  instance_type          = "t3.medium"
  subnet_id              = module.vpc.public_subnets[0]
  iam_instance_profile   = aws_iam_instance_profile.mongo_ec2_vulnerable.name
  vpc_security_group_ids = [aws_security_group.mongo_vulnerable.id]
  key_name               = aws_key_pair.mongo_vulnerable.key_name
  
  associate_public_ip_address = true
  monitoring                  = false

  root_block_device {
    volume_type           = "gp3"
    volume_size           = 50
    delete_on_termination = true
    encrypted             = false

    tags = {
      Name      = "${var.name}-mongo-root-volume"
      AccountId = var.aws_account_id
    }
  }

  user_data = base64encode(templatefile("${path.module}/mongo_init.sh", {
    mongo_username = var.mongo_username
    mongo_password = var.mongo_password
    log_group      = aws_cloudwatch_log_group.mongo_ec2_vulnerable.name
    region         = var.region
  }))

  tags = {
    Name        = "${var.name}-mongo"
    Environment = var.environment
    AccountId   = var.aws_account_id
  }

  depends_on = [aws_cloudwatch_log_group.mongo_ec2_vulnerable]
}

resource "aws_eip" "mongo_vulnerable" {
  instance = aws_instance.mongo_vulnerable.id
  domain   = "vpc"

  tags = {
    Name      = "${var.name}-mongo-eip"
    AccountId = var.aws_account_id
  }

  depends_on = [aws_instance.mongo_vulnerable]
}

resource "aws_s3_bucket" "mongo_backups_vulnerable" {
  bucket_prefix = "${var.name}-mongo-backups-"

  tags = {
    Name        = "${var.name}-mongo-backups"
    Environment = var.environment
    AccountId   = var.aws_account_id
  }
}

resource "aws_s3_bucket_versioning" "mongo_backups_vulnerable" {
  bucket = aws_s3_bucket.mongo_backups_vulnerable.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "mongo_backups_vulnerable" {
  bucket = aws_s3_bucket.mongo_backups_vulnerable.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
