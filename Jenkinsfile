
pipeline {
    agent {
        label 'worker-node'
    }

    environment {
        AWS_ACCESS_KEY_ID = credentials('aws-access-key-id')
        AWS_SECRET_ACCESS_KEY = credentials('aws-secret-access-key')
        TF_LOG = 'INFO'
    }

    stages {

        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Set Environment') {
            steps {
                script {
                    def targetBranch = env.CHANGE_TARGET ?: env.BRANCH_NAME

                    if (targetBranch == 'main') {
                        env.TF_WORKSPACE = 'prod'
                        env.TF_VAR_FILE = 'prod.tfvars'
                    }
                    else if (targetBranch == 'test') {
                        env.TF_WORKSPACE = 'test'
                        env.TF_VAR_FILE = 'test.tfvars'
                    }
                    else if (targetBranch == 'dev') {
                        env.TF_WORKSPACE = 'dev'
                        env.TF_VAR_FILE = 'dev.tfvars'
                    }
                    else {
                        error("Unsupported branch: ${targetBranch}")
                    }

                    echo "Selected Environment: ${env.TF_WORKSPACE}"
                    echo "Selected Variable File: ${env.TF_VAR_FILE}"
                }
            }
        }

        stage('TFLint') {
            when {
                anyOf {
                    branch 'main'
                    branch 'test'
                    branch 'dev'
                    changeRequest()
                }
            }
            steps {
                sh '''
                    tflint --init
                    tflint -f compact
                '''
            }
        }

        stage('Trivy Security Scan') {
            when {
                anyOf {
                    branch 'main'
                    branch 'test'
                    branch 'dev'
                    changeRequest()
                }
            }
            steps {
                sh '''
                    trivy config \
                    --severity HIGH,CRITICAL \
                    --exit-code 0 \
                    .
                '''
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init'
            }
        }

        stage('Terraform Format') {
            steps {
                sh 'terraform fmt -check'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Select Workspace') {
            steps {
                sh '''
                    terraform workspace select "$TF_WORKSPACE" || \
                    terraform workspace new "$TF_WORKSPACE"
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                    terraform plan \
                    -var-file="$TF_VAR_FILE" \
                    -no-color \
                    -input=false \
                    -out=tfplan
                '''

                archiveArtifacts artifacts: 'tfplan',
                                 fingerprint: true
            }
        }

        stage('Production Approval') {
            when {
                allOf {
                    branch 'main'
                    not { changeRequest() }
                }
            }
            steps {
                input message: 'Approve Terraform deployment to PRODUCTION?',
                      ok: 'Deploy'
            }
        }

        stage('Terraform Apply') {
            when {
                allOf {
                    anyOf {
                        branch 'main'
                        branch 'test'
                        branch 'dev'
                    }
                    not { changeRequest() }
                }
            }
            steps {
                sh '''
                    terraform apply \
                    -auto-approve \
                    -input=false \
                    tfplan
                '''
            }
        }
    }

    post {
        success {
            echo 'Terraform pipeline completed successfully!'
        }

        failure {
            echo 'Terraform pipeline failed. Check the console output.'
        }
    }
}