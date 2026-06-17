#!/bin/bash

echo "=== Installing Java ==="
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk

echo "=== Adding Jenkins Repository ==="
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc > /dev/null
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update
sudo apt-get install -y jenkins

echo "=== Installing Docker (for pipeline builds) ==="
sudo apt-get install -y docker.io
sudo usermod -aG docker jenkins
sudo systemctl enable docker
sudo systemctl start docker

echo "=== Installing AWS CLI ==="
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
sudo apt-get install -y unzip
unzip awscliv2.zip
sudo ./aws/install

echo "=== Installing kubectl ==="
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/

echo "=== Enabling Jenkins ==="
sudo systemctl enable jenkins
sudo systemctl restart jenkins

echo ""
echo "=== Initial Admin Password ==="
sleep 20
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo ""
echo "Done! Access Jenkins at http://<public_ip>:8080"
