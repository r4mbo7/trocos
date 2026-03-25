# Déployer sur Heroku

Heroku est un PaaS reconnu qui simplifie le déploiement de TrocOS. Il gère PostgreSQL, SSL et les déploiements depuis votre dépôt Git.

## 1. Créer votre application

Inscrivez-vous sur [heroku.com](https://heroku.com) et créez une nouvelle application depuis le tableau de bord ou le CLI :

```sh
heroku create <nom-de-votre-app>
```

## 2. Ajouter Heroku Postgres

```sh
heroku addons:create heroku-postgresql:essential-0 --app <nom-de-votre-app>
```

Cela provisionne une base de données PostgreSQL et définit automatiquement `DATABASE_URL`.

## 3. Définir les variables de configuration

```sh
heroku config:set RAILS_ENV=production --app <nom-de-votre-app>
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key) --app <nom-de-votre-app>
heroku config:set SECRET_KEY_BASE=$(rails secret) --app <nom-de-votre-app>
```

## 4. Déployer

Connectez votre dépôt GitLab ou GitHub depuis le tableau de bord Heroku (Paramètres → Déploiement), ou poussez directement :

```sh
heroku git:remote --app <nom-de-votre-app>
git push heroku main
```

## 5. Lancer les migrations et la configuration initiale

```sh
heroku run bash --app <nom-de-votre-app>
```

Puis :

```sh
bundle exec rails db:migrate
bundle exec rails trocos:setup
```

La tâche `trocos:setup` crée votre premier compte administrateur.

## 6. Ouvrir votre application

```sh
heroku open --app <nom-de-votre-app>
```

Votre instance TrocOS est disponible à `https://<nom-de-votre-app>.herokuapp.com`.

## Optionnel : Domaine personnalisé

```sh
heroku domains:add www.example.com --app <nom-de-votre-app>
heroku certs:auto:enable --app <nom-de-votre-app>
```

Heroku génère automatiquement un certificat Let's Encrypt quand l'ACM SSL est activé.
