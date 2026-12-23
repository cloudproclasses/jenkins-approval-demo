pipeline {
    agent none   // each stage asks for its own agent, so approvals never block one

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        VERSION = "1.0.${BUILD_NUMBER}"
    }

    stages {
        stage('Build') {
            agent any
            steps {
                sh 'docker build --target test    -t shop-api-test:$VERSION .'
                sh 'docker build --target release -t shop-api:$VERSION .'
            }
        }

        // ---------- PARALLEL EXECUTION ----------
        stage('Quality Checks') {
            parallel {
                stage('Unit Tests') {
                    agent any
                    steps {
                        sh 'docker run --name unit-$VERSION shop-api-test:$VERSION python -m pytest -v --junitxml=/tmp/report.xml'
                    }
                    post {
                        always {
                            sh 'docker cp unit-$VERSION:/tmp/report.xml report.xml'
                            sh 'docker rm -f unit-$VERSION'
                            junit 'report.xml'
                        }
                    }
                }
                stage('Lint') {
                    agent any
                    steps {
                        sh 'docker run --rm shop-api-test:$VERSION flake8 --max-line-length 100 app tests'
                    }
                }
                stage('Security Scan') {
                    agent any
                    steps {
                        sh 'docker run --rm shop-api-test:$VERSION bandit -r app'
                    }
                }
            }
        }

        stage('Deploy to Staging') {
            agent any
            steps {
                sh 'sh deploy.sh staging 5001 $VERSION'
            }
        }

        // ---------- APPROVAL GATE 1: input as a step ----------
        stage('QA Sign-off') {
            options { timeout(time: 1, unit: 'HOURS') }
            steps {
                input message: "Is ${VERSION} working on staging? http://localhost:5001", ok: 'QA passed'
            }
        }

        // ---------- APPROVAL GATE 2: input as a stage directive ----------
        stage('Deploy to Production') {
            options { timeout(time: 1, unit: 'HOURS') }
            input {
                message 'Release to PRODUCTION?'
                ok 'Approve release'
                submitter 'release-manager'      // Jenkins admins can always approve too
                submitterParameter 'APPROVED_BY'
                parameters {
                    string(name: 'CHANGE_TICKET', defaultValue: 'CHG-1001', description: 'Change request number')
                }
            }
            agent any
            steps {
                echo "Approved by ${APPROVED_BY}, ticket ${CHANGE_TICKET}"
                sh 'sh deploy.sh production 5002 $VERSION'
            }
        }
    }

    post {
        success { echo "RELEASED: ${VERSION} is live at http://localhost:5002" }
        aborted { echo "STOPPED: ${VERSION} was rejected or timed out. Production is unchanged." }
        failure { echo "FAILED: ${VERSION} did not pass. Check the red stage." }
    }
}
