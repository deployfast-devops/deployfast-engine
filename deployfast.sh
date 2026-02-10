#!/bin/bash

REPO_URL=$1
APP_NAME=$(basename "$REPO_URL" .git)

echo "Cloning repo..."
git clone $REPO_URL
cd $APP_NAME

echo "Detecting project type..."

if [ -f "package.json" ]; then
    TYPE="node"
    PORT=3000
elif [ -f "requirements.txt" ]; then
    TYPE="python"
    PORT=5000
else
    echo "Unknown project type"
    exit 1
fi

echo "Generating Dockerfile..."

if [ "$TYPE" == "node" ]; then
cat > Dockerfile <<EOF
FROM node:18
WORKDIR /app
COPY . .
RUN npm install
EXPOSE 3000
CMD ["npm","start"]
EOF
fi

if [ "$TYPE" == "python" ]; then
cat > Dockerfile <<EOF
FROM python:3.10
WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
EXPOSE 5000
CMD ["python","app.py"]
EOF
fi

echo "Generating docker-compose..."

cat > docker-compose.yml <<EOF
version: '3'
services:
  app:
    build: .
    ports:
      - "80:$PORT"
EOF

echo "Starting container..."
docker-compose up -d --build

echo "Deployed at http://SERVER_IP"
