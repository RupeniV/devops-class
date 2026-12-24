pipeline {
  agent any
  options { disableConcurrentBuilds() }
  triggers { pollSCM('H/2 * * * *') }
  environment { TAG = "b${BUILD_NUMBER}" }
  stages {
    stage('Check and build') {
      steps {
        sh 'python3 -m py_compile app.py'
        sh 'docker compose config -q'
        sh 'docker build -t classapp:$TAG .'
      }
    }
    stage('Create network') {
      steps {
        dir('infra') {
          sh 'terraform init -input=false'
          sh 'terraform validate'
          sh 'terraform plan -out=plan'
          sh 'terraform apply -input=false plan'
        }
      }
    }
    stage('Deploy and test') {
      steps {
        sh 'docker compose up -d'
        sh "bash smoke.sh"
      }
    }
  }
}
