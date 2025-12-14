pipeline {
    agent any

    environment {
        AWS_REGION         = "us-east-1"
        CLUSTER_NAME       = "flower-shop-cluster"
        K8S_NAMESPACE      = "flower-shop"

        // ECR repo names (Terraform creates them in ecr.tf)
        ECR_FRONTEND_REPO  = "flower-shop-frontend"
        ECR_BACKEND_REPO   = "flower-shop-backend"
    }

    stages {
        stage('Checkout Code') {
            steps {
                git branch: 'main', url: 'https://github.com/saifelmasry1/flower-shop.git'
            }
        }

        stage('Init Vars') {
            steps {
                script {
                    env.ACCOUNT_ID = sh(
                        script: 'aws sts get-caller-identity --query Account --output text',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse --short HEAD',
                        returnStdout: true
                    ).trim()

                    env.ECR_FRONTEND = "${env.ACCOUNT_ID}.dkr.ecr.${env.AWS_REGION}.amazonaws.com/${env.ECR_FRONTEND_REPO}"
                    env.ECR_BACKEND  = "${env.ACCOUNT_ID}.dkr.ecr.${env.AWS_REGION}.amazonaws.com/${env.ECR_BACKEND_REPO}"

                    echo "ACCOUNT_ID=${env.ACCOUNT_ID}"
                    echo "IMAGE_TAG=${env.IMAGE_TAG}"
                }
            }
        }

        stage('Build Docker Images') {
            steps {
                sh '''
                  set -e
                  echo "Building Frontend..."
                  docker build -t flower-shop-frontend:${IMAGE_TAG} ./client

                  echo "Building Backend..."
                  docker build -t flower-shop-backend:${IMAGE_TAG} ./server
                '''
            }
        }

        stage('AWS ECR Login') {
            steps {
                sh '''
                  set -e
                  aws ecr get-login-password --region $AWS_REGION \
                    | docker login --username AWS --password-stdin ${ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
                '''
            }
        }

        stage('Tag & Push Images') {
            steps {
                sh '''
                  set -e
                  # Tag commit tag
                  docker tag flower-shop-frontend:${IMAGE_TAG} $ECR_FRONTEND:${IMAGE_TAG}
                  docker tag flower-shop-backend:${IMAGE_TAG}  $ECR_BACKEND:${IMAGE_TAG}

                  # Also keep latest (useful for simple manifests)
                  docker tag flower-shop-frontend:${IMAGE_TAG} $ECR_FRONTEND:latest
                  docker tag flower-shop-backend:${IMAGE_TAG}  $ECR_BACKEND:latest

                  docker push $ECR_FRONTEND:${IMAGE_TAG}
                  docker push $ECR_BACKEND:${IMAGE_TAG}
                  docker push $ECR_FRONTEND:latest
                  docker push $ECR_BACKEND:latest
                '''
            }
        }

        stage('Deploy to EKS') {
            steps {
                sh '''
                  set -e
                  aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION

                  # Create/update base manifests (namespace, services, deployments)
                  kubectl apply -f k8s/flower-shop-app-node.yaml

                  # Pin the deployments to the new image tag (avoid relying on :latest)
                  kubectl -n $K8S_NAMESPACE set image deployment/backend backend=$ECR_BACKEND:${IMAGE_TAG}
                  kubectl -n $K8S_NAMESPACE set image deployment/flower-shop-frontend frontend=$ECR_FRONTEND:${IMAGE_TAG}

                  kubectl -n $K8S_NAMESPACE rollout status deployment/backend --timeout=180s
                  kubectl -n $K8S_NAMESPACE rollout status deployment/flower-shop-frontend --timeout=180s
                '''
            }
        }

        stage('Bootstrap Monitoring') {
            steps {
                sh '''
                  set -e
                  aws eks update-kubeconfig --name $CLUSTER_NAME --region $AWS_REGION
                  bash k8s/setup-monitoring.sh
                '''
            }
        }
    }

    post {
        success {
            echo "Deployment Completed Successfully ✔"
        }
        failure {
            echo "Deployment Failed ❌"
        }
    }
}
