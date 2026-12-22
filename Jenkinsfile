pipeline {
    agent any

    tools {
        maven 'Maven3'
        jdk 'JDK21'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/mannii2001/habit-app-jenkins-and-gitOps-deployment.git'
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


    }

    post {
        always {
            cleanWs()
        }
    }
}

