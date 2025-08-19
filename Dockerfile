FROM node:20-alpine AS front-build

WORKDIR /app

COPY frontend ./

RUN npm install
RUN npm run build

FROM maven:3.8.3-openjdk-17 as mvn-build

WORKDIR /app
COPY backend ./
COPY --from=front-build /app/build ./src/main/resources/static/

RUN mvn clean package -DskipTests

FROM eclipse-temurin:17-jdk-jammy as final

WORKDIR /app

COPY --from=mvn-build /app/target/*.jar ./app.jar

EXPOSE 8080

ENTRYPOINT [ "java", "-jar" , "app.jar"]
