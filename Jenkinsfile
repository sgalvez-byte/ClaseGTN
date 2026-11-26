pipeline {
    agent any

    environment {
        IMAGE   = 'clasegtn'
        TAG     = "${env.BUILD_NUMBER}"
        SERVICE = 'sitio'
    }

    stages {
        stage('Construir') {
            steps {
                sh 'docker build -t $IMAGE:$TAG .'
            }
        }

        stage('Probar') {
            steps {
                sh '''
                    test -d BASICA
                    docker run -d --name prueba-$TAG -p 8081:80 $IMAGE:$TAG
                    sleep 5
                    curl -fsS -o /dev/null http://localhost:8081
                '''
            }
            post {
                always { sh 'docker rm -f prueba-$TAG || true' }
            }
        }

        stage('Desplegar') {
            steps {
                sh '''
                    docker service update --image $IMAGE:$TAG \
                      --update-parallelism 1 --update-delay 10s \
                      --update-failure-action rollback $SERVICE
                '''
            }
        }

        stage('Verificar') {
            steps {
                sh 'sleep 5 && curl -fsS -o /dev/null http://localhost && docker service ps $SERVICE | head -5'
            }
        }

        stage('Limpiar') {
            steps {
                sh 'docker image prune -f'
            }
        }
    }
}
