#!/bin/bash
set -e

echo "🚀 Déploiement Vasco"

echo "📦 Pull des images..."
docker compose pull

echo "🔄 Restart des services..."
docker compose up -d

echo "📋 Conteneurs actifs :"
docker ps

echo "✅ Déploiement terminé."
