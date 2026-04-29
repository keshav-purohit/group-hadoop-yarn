FROM maven:3.9.6-eclipse-temurin-11

WORKDIR /app

# Copy ARCADE tools
COPY tools/ /tools/

# Give execution permission
RUN chmod -R 755 /tools/

# Default shell
CMD ["bash"]