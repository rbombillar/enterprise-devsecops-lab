# =========================================================================
# WEBGOAT CUSTOM PRODUCTION IMAGE
# =========================================================================
# Custom container image optimized for Java 25 and secure runtime execution.

FROM docker.io/eclipse-temurin:25-jdk-noble

LABEL name="WebGoat: A deliberately insecure Web Application"
LABEL maintainer="WebGoat team"

# Install essential diagnostic tools and configure non-root user permissions.
RUN apt-get update && \
    apt-get install -y curl && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -ms /bin/bash webgoat && \
    chgrp -R 0 /home/webgoat && \
    chmod -R g=u /home/webgoat

USER webgoat

# Copy the pre-built artifact from the CI/CD pipeline build stage.
COPY --chown=webgoat target/webgoat-*.jar /home/webgoat/webgoat.jar

# Standard ports: 8080 (Web Interface), 9090 (Management/API).
EXPOSE 8080
EXPOSE 9090

ENV TZ=Europe/Amsterdam

# Key integration point: Defining the fixed working directory is mandatory
# for ArgoCD/Kubernetes consistency, ensuring absolute paths for volumes 
# and file permissions are always correctly resolved.
WORKDIR /home/webgoat

# Runtime configuration:
# - JVM 'add-opens' flags are required to bypass module encapsulation for specific legacy framework components.
# - 'running.in.docker=true': Custom property to trigger container-specific app behavior.
ENTRYPOINT [ "java", \
   "-Duser.home=/home/webgoat", \
   "-Dfile.encoding=UTF-8", \
   "--add-opens", "java.base/java.lang=ALL-UNNAMED", \
   "--add-opens", "java.base/java.util=ALL-UNNAMED", \
   "--add-opens", "java.base/java.lang.reflect=ALL-UNNAMED", \
   "--add-opens", "java.base/java.text=ALL-UNNAMED", \
   "--add-opens", "java.desktop/java.beans=ALL-UNNAMED", \
   "--add-opens", "java.desktop/java.awt.font=ALL-UNNAMED", \
   "--add-opens", "java.base/sun.nio.ch=ALL-UNNAMED", \
   "--add-opens", "java.base/java.io=ALL-UNNAMED", \
   "--add-opens", "java.base/java.util=ALL-UNNAMED", \
   "--add-opens", "java.base/sun.nio.ch=ALL-UNNAMED", \
   "--add-opens", "java.base/java.io=ALL-UNNAMED", \
   "-Drunning.in.docker=true", \
   "-jar", "webgoat.jar", "--server.address", "0.0.0.0" ]

# Healthcheck endpoint used by Kubernetes/Orchestrators to verify service availability.
HEALTHCHECK --interval=5s --timeout=3s \
  CMD curl --fail http://localhost:8080/WebGoat/actuator/health || exit 1
