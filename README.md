# DailyBook Project

## Aperçu
Application DailyBook (API, frontend et services), déployable en production via Docker Compose sur un serveur Linux.

## Prérequis
- Serveur Linux (Ubuntu/Debian/CentOS recommandés)
- Accès sudo
- Docker (>= 24) et Docker Compose Plugin
- Domaine(s) configurés (DNS A/AAAA vers le serveur):
  - `DOMAIN_API` (ex: api.vasco.fr)
  - `DOMAIN_PORTAINER` (ex: portainer.vasco.fr)
- Comptes/Clés pour services externes:
  - Brevo (Emailing): `BREVO_API_KEY`, `BREVO_EMAIL`
  - AWS S3: `AWS_REGION`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_BUCKET_NAME`, `NEXT_PUBLIC_BUCKET_HOSTNAME`
  - Firebase (client): `NEXT_PUBLIC_FIREBASE_*`
  - Firebase (admin): `FIREBASE_ADMIN_PATH` vers le JSON de service
  - Sentry: `SENTRY_DSN`
  - Weather API: `NEXT_PUBLIC_WEATHER_API_KEY`
- Base de données Postgres (ou le service DB du compose): `POSTGRES_*`, `DATABASE_URL`

## Services (production)
Les services sont définis dans `docker-compose-prod.yml`. Typiquement:
- API Backend (port `API_PORT`) – dépend de Postgres
- Frontend (Next.js/React) – utilise les variables `NEXT_PUBLIC_*`
- Postgres – base de données `POSTGRES_DB`, accessible via `POSTGRES_HOST`, `POSTGRES_PORT`
- Portainer – UI d’administration Docker via `DOMAIN_PORTAINER`
- Reverse proxy / TLS (selon votre stack, ex: Traefik/Nginx) – utilise `EMAIL_LETSENCRYPT` pour l’obtention de certificats
- Intégrations externes: Brevo, AWS S3, Firebase, Sentry

Note: La liste exacte dépend de votre `docker-compose-prod.yml`.

## Installation de Docker (Linux)
```bash
# Ubuntu/Debian
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/$(. /etc/os-release; echo "$ID")/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$(. /etc/os-release; echo "$ID") $(. /etc/os-release; echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Démarrer et activer docker
sudo systemctl enable --now docker

# Vérifier
docker --version
docker compose version
```

## Configuration
1. Copier le fichier `.env.example` en `.env` et renseigner toutes les variables:
   - Base de données: `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_HOST`, `POSTGRES_PORT`, `DATABASE_URL`
   - Application: `API_PORT`, `DOMAIN_API`, `DOMAIN_PORTAINER`, `EMAIL_LETSENCRYPT`
   - Frontend/Intégrations: `NEXT_PUBLIC_API_URL`, `NEXT_PUBLIC_BUCKET_HOSTNAME`, `NEXT_PUBLIC_FIREBASE_*`, `SENTRY_DSN`, `NEXT_PUBLIC_WEATHER_API_KEY`
   - AWS S3: `AWS_REGION`, `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_BUCKET_NAME`
   - Brevo: `BREVO_API_KEY`, `BREVO_EMAIL`
   - Firebase Admin: `FIREBASE_ADMIN_PATH` (chemin absolu ou volume monté vers le JSON de service)

2. Créer les dossiers de volumes si nécessaires (logs, data, certs) selon `docker-compose-prod.yml`.
3. Ouvrir les ports requis dans le firewall (80/443 pour HTTP/HTTPS, autres ports si besoin).

## Déploiement en production
Deux options:

### Option A: via Docker Compose
```bash
# Dans le répertoire du projet
cp .env.example .env
# Éditer .env et mettre vos valeurs

# Lancer en arrière-plan
docker compose -f docker-compose-prod.yml up -d

# Vérifier les services
docker compose -f docker-compose-prod.yml ps

# Logs temps réel
docker compose -f docker-compose-prod.yml logs -f

# Mettre à jour (pull images et redéployer)
docker compose -f docker-compose-prod.yml pull
docker compose -f docker-compose-prod.yml up -d

# Arrêter
docker compose -f docker-compose-prod.yml down
```

### Option B: via script `deploy.sh`
Le script automatise certaines étapes (pull, rebuild, prune, etc.). Assurez-vous qu’il est exécutable:
```bash
chmod +x deploy.sh
./deploy.sh
```

## DNS et TLS
- Pointer vos domaines vers l’IP du serveur (enregistrements A/AAAA).
- Le reverse proxy (Traefik/Nginx) gérera l’obtention de certificats Let’s Encrypt via `EMAIL_LETSENCRYPT`.
- Vérifier que les ports 80 et 443 sont ouverts.

## Variables d’environnement (extrait)
Voir `/.env.example` pour la liste complète. Principales:
- Base de données: `POSTGRES_DB`, `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_HOST=db`, `POSTGRES_PORT`, `DATABASE_URL`
- API: `API_PORT`, `NEXT_PUBLIC_API_URL`, `DOMAIN_API`
- Portainer: `DOMAIN_PORTAINER`
- S3: `AWS_*`, `NEXT_PUBLIC_BUCKET_HOSTNAME`
- Firebase: `NEXT_PUBLIC_FIREBASE_*`, `FIREBASE_ADMIN_PATH`
- Sentry: `SENTRY_DSN`
- Weather: `NEXT_PUBLIC_WEATHER_API_KEY`

## Bonnes pratiques
- Ne jamais commiter `.env` en clair.
- Utiliser des secrets Docker (`x-secrets` ou `secrets:`) ou un coffre (Vault, AWS Secrets Manager) pour la prod.
- Mettre en place des sauvegardes pour Postgres (dump régulier, snapshots).
- Surveiller les logs et métriques (Portainer, Sentry, etc.).
- Activer les mises à jour de sécurité du système.

## Dépannage
- `docker compose ... logs -f` pour inspecter un service.
- Vérifier la connectivité DB via `psql` ou le container Postgres.
- Contrôler les variables d’environnement et la résolution DNS des domaines.
- S’assurer que les chemins de volumes et permissions sont corrects.

## Structure du projet
- `docker-compose-prod.yml` – orchestration des services pour la production
- `deploy.sh` – script d’automatisation du déploiement
- `.env.example` – exemple de configuration
