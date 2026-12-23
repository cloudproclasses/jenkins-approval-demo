FROM docker:cli AS docker

FROM jenkins/jenkins:lts-jdk21
USER root
# Docker client only; it talks to the host's Docker through the mounted socket
COPY --from=docker /usr/local/bin/docker /usr/local/bin/docker
COPY --from=docker /usr/local/libexec/docker/cli-plugins/docker-buildx /usr/local/libexec/docker/cli-plugins/docker-buildx
RUN jenkins-plugin-cli --plugins workflow-aggregator git junit timestamper pipeline-graph-view matrix-auth
# 4 executors, so the three parallel stages really run at the same time
COPY executors.groovy /usr/share/jenkins/ref/init.groovy.d/executors.groovy
