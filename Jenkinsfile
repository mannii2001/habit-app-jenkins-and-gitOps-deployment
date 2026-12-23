pipeline {
    agent any

    tools {
        maven 'Maven3'
        jdk 'JDK21'
    }

    environment {
        NEXUS_URL_HABIT_APP = '10.0.20.34:8082'
        GITOPS_REPO = 'github.com/mannii2001/habit-tracker-gitops-only.git'
        HELM_PATH = 'helm/habit-tracker'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/mannii2001/habit-app-jenkins-and-gitOps-deployment.git'

                script {

                    env.GIT_SHA = sh(
                        script: 'git rev-parse HEAD',
                        returnStdout: true
                    ).trim()

                    env.IMAGE_TAG = sh(
                        script: 'git rev-parse HEAD',
                        returnStdout: true
                    ).trim()

                    echo "Image Tag: ${IMAGE_TAG}"
                    echo "Git SHA: ${GIT_SHA}"
                }
            }
        }

        stage('Build & Test') {
            steps {
                // Compiles code, runs JUnit tests, generates JaCoCo report, and packages habit-tracker.jar
                sh 'mvn clean package'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                echo 'Running SonarQube analysis for habit-app...'

                withSonarQubeEnv('sonarqube') {
                    script {
                        def scannerHome = tool 'SonarScanner'

                        sh """
                            ${scannerHome}/bin/sonar-scanner \
                            -Dsonar.projectKey=habbit-app \
                            -Dsonar.projectName=habit-app \
                            -Dsonar.sourceEncoding=UTF-8
                        """
                    }
                }
            }
        }
        stage('Quality Gate'){
            steps{
                echo 'Checking SonarQube Quality Gate'

                timeout(time: 10, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                echo 'Building Docker image for habit-app...'
                 sh """
                            docker build -t habit-app:${env.GIT_SHA} .
                    """
            }
        }

        stage('Push Docker Image') {
           steps{
                withCredentials(bindings: [usernamePassword(credentialsId: 'nexus-credentials', usernameVariable: 'NEXUS_USERNAME', passwordVariable: 'NEXUS_PASSWORD')]) {
                    script {
                        echo "Pushing Docker image to Nexus Repository"
                       
                        sh """
                            docker login -u $NEXUS_USERNAME -p $NEXUS_PASSWORD ${NEXUS_URL_HABIT_APP}
                            docker tag habit-app:${env.GIT_SHA} ${NEXUS_URL_HABIT_APP}/repository/docker-repo/habit-app:${env.GIT_SHA}
                            docker push ${NEXUS_URL_HABIT_APP}/repository/docker-repo/habit-app:${env.GIT_SHA}
                            docker logout ${NEXUS_URL_HABIT_APP}
                        """

                    }
                }
            }
        }

        stage('Update GitOps Repo') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'github-pat-creds',
                    usernameVariable: 'GIT_USER',
                    passwordVariable: 'GIT_TOKEN'
                )]) {
                    sh '''
                        set -e
                        rm -rf gitops-repo

                        git clone "https://${GIT_USER}:${GIT_TOKEN}@${GITOPS_REPO}" gitops-repo
                        cd gitops-repo

                        sed -i 's|^  tag:.*|  tag: "'"${IMAGE_TAG}"'"|' "${HELM_PATH}/values.yaml"

                        git diff "${HELM_PATH}/values.yaml"

                        git config user.name "jenkins-ci"
                        git config user.email "jenkins@local"
                        git add "${HELM_PATH}/values.yaml"
                        git commit -m "chore: update image tag to ${IMAGE_TAG}"
                        git push origin main
                    '''
                }
            }
        }


    }

    post {
        always {
            cleanWs()
        }
    }
}

