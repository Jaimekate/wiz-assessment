#!/bin/bash
set -e

MONGO_USERNAME=${mongo_username}
MONGO_PASSWORD=${mongo_password}
LOG_GROUP=${log_group}
REGION=${region}

yum update -y

wget https://s3.amazonaws.com/amazoncloudwatch-agent/amazon_linux/amd64/latest/amazon-cloudwatch-agent.rpm
rpm -U ./amazon-cloudwatch-agent.rpm

cat > /opt/aws/amazon-cloudwatch-agent/etc/config.json << 'EOF'
{
  "agent": { "metrics_collection_interval": 60, "run_as_user": "root" },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          { "file_path": "/var/log/messages", "log_group_name": "${log_group}", "log_stream_name": "{instance_id}/system-logs" },
          { "file_path": "/var/log/secure", "log_group_name": "${log_group}", "log_stream_name": "{instance_id}/secure-logs" },
          { "file_path": "/var/log/mongod.log", "log_group_name": "${log_group}", "log_stream_name": "{instance_id}/mongodb-logs" }
        ]
      }
    }
  }
}
EOF

/opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config \
  -m ec2 \
  -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

amazon-linux-extras install -y mongodb44-server

systemctl enable mongod
systemctl start mongod

sleep 5

mongosh <<MONGO_SETUP
use admin
db.createUser({
  user: "$MONGO_USERNAME",
  pwd: "$MONGO_PASSWORD",
  roles: ["root"]
})
MONGO_SETUP

echo "MongoDB setup complete" >> /var/log/messages
