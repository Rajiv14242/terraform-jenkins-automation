
pipeline {
    agent {
        label 'remoteNode'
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
                    def environments = [main: 'prod', test: 'test', dev: 'dev']
                    if (!environments.containsKey(targetBranch)) {
                     error("Unsupported branch: ${targetBranch}")
                    }
                    env.DEPLOY_ENV = environments[targetBranch]
                    env.TF_VAR_FILE = "${env.DEPLOY_ENV}.tfvars"

                     echo "Selected Environment: ${env.DEPLOY_ENV}"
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
                    terraform workspace select "$DEPLOY_ENV"  || \
                    terraform workspace new "$DEPLOY_ENV" 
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