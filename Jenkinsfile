pipeline {
    agent any

    parameters {
        choice(name: 'ACTION', choices: ['apply', 'destroy'], description: 'Terraform action to perform')
    }

    environment {
        AWS_DEFAULT_REGION = 'ap-south-1'
        // Assumes AWS credentials are configured in Jenkins credentials manager under 'aws-credentials-id'
        AWS_ACCESS_KEY_ID     = credentials('aws-access-key-id')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh 'terraform plan -out=tfplan'
            }
        }

        stage('Terraform Apply/Destroy') {
            steps {
                script {
                    if (params.ACTION == 'apply') {
                        sh 'terraform apply -auto-approve tfplan'
                    } else {
                        sh 'terraform destroy -auto-approve'
                    }
                }
            }
        }

        stage('Configure Servers via Ansible') {
            when {
                expression { params.ACTION == 'apply' }
            }
            steps {
                script {
                    // Extract infrastructure details from Terraform outputs
                    def bastionIp = sh(script: 'terraform output -raw bastion_public_ip', returnStdout: true).trim()
                    def app1Ip    = sh(script: 'terraform output -raw app_server_1_private_ip', returnStdout: true).trim()
                    def app2Ip    = sh(script: 'terraform output -raw app_server_2_private_ip', returnStdout: true).trim()
                    def s3Bucket  = sh(script: 'terraform output -raw s3_backup_bucket', returnStdout: true).trim()

                    // Generate ssh.cfg for Ansible SSH tunneling through Bastion
                    sh """
                    cat <<EOF > ansible/ssh.cfg
Host bastion
  HostName ${bastionIp}
  User ubuntu
  IdentityFile ../demo-key.pem
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null

Host 10.0.3.* 10.0.4.*
  ProxyCommand ssh -F ssh.cfg -W %h:%p bastion
  User ubuntu
  IdentityFile ../demo-key.pem
  StrictHostKeyChecking no
  UserKnownHostsFile /dev/null
EOF
                    """

                    // Generate Ansible inventory file
                    sh """
                    cat <<EOF > ansible/hosts
[app_servers]
app1 ansible_host=${app1Ip} peer_ip=${app2Ip} s3_bucket_name=${s3Bucket}
app2 ansible_host=${app2Ip} peer_ip=${app1Ip} s3_bucket_name=${s3Bucket}
EOF
                    """

                    // Secure the generated SSH private key permission
                    sh 'chmod 600 demo-key.pem'

                    // Execute Ansible Playbook
                    dir('ansible') {
                        sh 'ansible-playbook -i hosts playbook.yml'
                    }
                }
            }
        }
    }

    post {
        always {
            // Clean up temporary plan files and ssh sockets if any
            sh 'rm -f tfplan'
        }
        success {
            script {
                if (params.ACTION == 'apply') {
                    def albDns = sh(script: 'terraform output -raw grafana_alb_dns', returnStdout: true).trim()
                    echo "========================================================================"
                    echo "SUCCESS: Infrastructure is ready!"
                    echo "Grafana Dashboard is accessible at: http://${albDns}"
                    echo "========================================================================"
                } else {
                    echo "SUCCESS: Infrastructure destroyed!"
                }
            }
        }
    }
}
