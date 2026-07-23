# ============ ETAPE 1 : BUILD (Maven) ============
FROM maven:3.9-eclipse-temurin-11 AS build
WORKDIR /app

# Copier le pom d'abord (cache des dépendances)
COPY pom.xml .
RUN mvn dependency:go-offline -B

# Copier le code source et construire le WAR
COPY src ./src
RUN mvn clean package -DskipTests

# ============ ETAPE 2 : RUN (Tomcat 9) ============
# Tomcat 9 obligatoire : le projet utilise javax.* (pas jakarta.*)
FROM tomcat:9.0-jdk11-temurin
# Déployer le WAR comme application racine
RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /app/target/gestion_g2_spring_mvc.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
