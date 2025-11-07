#!/bin/bash

# Загружаем переменные из .env
source .env

echo "Starting Flask + PostgreSQL..."

# Останавливаем и удаляем старые контейнеры
docker stop flask-app postgres-db 2>/dev/null
docker rm flask-app postgres-db 2>/dev/null

# Создаем volume и сеть
docker volume create postgres-data 2>/dev/null
docker network create flask-network 2>/dev/null

# Запускаем PostgreSQL
echo "Starting PostgreSQL..."
docker run -d --name postgres-db \
  --network flask-network \
  -e POSTGRES_DB=$POSTGRES_DB \
  -e POSTGRES_USER=$POSTGRES_USER \
  -e POSTGRES_PASSWORD=$POSTGRES_PASSWORD \
  -v postgres-data:/var/lib/postgresql/data \
  -v $(pwd)/init_db.sql:/docker-entrypoint-initdb.d/init_db.sql \
  postgres:13-alpine

# Ждем БД
sleep 5

# Собираем и запускаем Flask
echo "Building Flask..."
docker build -t flask-app .

echo "Starting Flask..."
docker run -d --name flask-app \
  --network flask-network \
  -p 5000:5000 \
  -e POSTGRES_HOST=$POSTGRES_HOST \
  -e POSTGRES_DB=$POSTGRES_DB \
  -e POSTGRES_USER=$POSTGRES_USER \
  -e POSTGRES_PASSWORD=$POSTGRES_PASSWORD \
  flask-app

echo "Done! Check: http://localhost:5000"
docker ps