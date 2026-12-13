pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
    }

    environment {
        MAVEN_OPTS = '-Xms64m -Xmx128m -XX:+UseSerialGC'
        NEXUS_URL = 'http://nexus:8081/repository/springboot-artifacts'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main',
                    url: 'https://github.com/cherianr1/final-kubernetes-deployment.git'
            }
        }

        stage('Build JAR') {
            steps {
                sh 'chmod +x mvnw'
                sh './mvnw -B -ntp clean package -DskipTests'
                sh 'ls -lh target/*.jar'
            }
        }

        stage('Archive JAR') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar',
                    fingerprint: true
            }
        }

        stage('Upload to Nexus') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'nexus-credentials',
                    usernameVariable: 'NEXUS_USER',
                    passwordVariable: 'NEXUS_PASSWORD'
                )]) {
                    sh '''
                        set +x
                        curl --fail --show-error --silent \
                          -u "$NEXUS_USER:$NEXUS_PASSWORD" \
                          --upload-file target/helloworld-0.0.1-SNAPSHOT.jar \
                          "$NEXUS_URL/helloworld-0.0.1-SNAPSHOT.jar"
                    '''
                }
            }
        }
    }
}