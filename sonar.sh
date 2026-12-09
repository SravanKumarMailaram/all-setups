#! /bin/bash
#Launch an instance with 9000 and t2.medium
cd /opt/
wget https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-8.9.6.50800.zip
unzip sonarqube-8.9.6.50800.zip
yum install java-17-amazon-corretto -y
useradd sonar
chown sonar:sonar sonarqube-8.9.6.50800 -R
chmod 777 sonarqube-8.9.6.50800 -R
su - sonar

#run this on server manually
#sh /opt/sonarqube-8.9.6.50800/bin/linux/sonar.sh start
#echo "user=admin & password=admin"

GEMINI AI : FIXED SCRIPT
#!/bin/bash
set -e

# 1. Increase vm.max_map_count for Elasticsearch
sysctl -w vm.max_map_count=262144
grep -q "^vm.max_map_count=" /etc/sysctl.conf || echo "vm.max_map_count=262144" >> /etc/sysctl.conf

# 2. Install Java 11 (required for SonarQube 8.9.6) and unzip
yum install -y java-11-amazon-corretto unzip wget

# 3. Create sonar user and extract SonarQube in /opt
id -u sonar &>/dev/null || useradd sonar
cd /opt
wget -q -c https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-8.9.6.50800.zip
unzip -q -o sonarqube-8.9.6.50800.zip
chown -R sonar:sonar /opt/sonarqube-8.9.6.50800

# 4. Start SonarQube as the sonar user using the linux-x86-64 script
su - sonar -c "/opt/sonarqube-8.9.6.50800/bin/linux-x86-64/sonar.sh start"


ChatGPT : NEW SCRIPT

#!/bin/bash
set -e

# Install Java and dependencies
dnf install java-21-amazon-corretto-devel wget unzip -y

# Configure Elasticsearch
sysctl -w vm.max_map_count=524288
echo "vm.max_map_count=524288" > /etc/sysctl.d/99-sonarqube.conf

# Download SonarQube
cd /opt/
wget -q https://binaries.sonarsource.com/Distribution/sonarqube/sonarqube-26.12.0.136340.zip
unzip -q sonarqube-26.12.0.136340.zip
mv sonarqube-26.12.0.136340 sonarqube

# Create sonar user
useradd -r -s /sbin/nologin sonar

# Set permissions
chown -R sonar:sonar /opt/sonarqube

# Configure systemd service
cat > /etc/systemd/system/sonarqube.service <<'EOF'
[Unit]
Description=SonarQube Service
After=network.target

[Service]
Type=forking
User=sonar
Group=sonar
ExecStart=/opt/sonarqube/bin/linux-x86-64/sonar.sh start
ExecStop=/opt/sonarqube/bin/linux-x86-64/sonar.sh stop
LimitNOFILE=131072
LimitNPROC=8192
Restart=on-failure
TimeoutStartSec=300

[Install]
WantedBy=multi-user.target
EOF

# Start SonarQube
systemctl daemon-reload
systemctl enable sonarqube
systemctl start sonarqube

echo "SonarQube installation completed!"
echo "URL: http://YOUR_PUBLIC_IP:9000"
