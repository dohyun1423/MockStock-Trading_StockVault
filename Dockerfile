FROM eclipse-temurin:21-jdk-jammy AS build
WORKDIR /workspace

COPY gradle/ ./gradle/
COPY gradlew build.gradle settings.gradle ./
COPY src/main/ ./src/main/

# Windows checkout line endings must not affect the Linux build.
RUN sed -i 's/\r$//' gradlew && bash ./gradlew --no-daemon bootJar

FROM eclipse-temurin:21-jre-jammy
WORKDIR /app

RUN groupadd --gid 10001 app \
    && useradd --uid 10001 --gid app --home-dir /app --shell /usr/sbin/nologin app \
    && mkdir -p /app/logs \
    && chown app:app /app/logs

COPY --from=build /workspace/build/libs/mockstock-0.0.1-SNAPSHOT.jar /app/app.jar

ENV SPRING_PROFILES_ACTIVE=prod
ENV JAVA_TOOL_OPTIONS="-Xms64m -Xmx256m -Duser.timezone=Asia/Seoul -Dfile.encoding=UTF-8"

USER app
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
