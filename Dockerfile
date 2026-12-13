# ---- Build stage ----
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /workspace
COPY pom.xml .
RUN mvn -q -B dependency:go-offline
COPY src ./src
RUN mvn -q -B package -DskipTests

# ---- Run stage ----
# Episode 11 swaps this for a distroless image and runs as non-root.
# Episode 1 keeps it simple on purpose.
FROM eclipse-temurin:21-jre
WORKDIR /app
COPY --from=build /workspace/target/orders-api.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-XX:MaxRAMPercentage=75", "-jar", "/app/app.jar"]
