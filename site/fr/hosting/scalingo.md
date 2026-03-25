# Déployer sur Scalingo

Scalingo est un PaaS français, particulièrement adapté aux déploiements TrocOS pour les communautés européennes. Il gère PostgreSQL, SSL et la mise à l'échelle automatiquement.

## 1. Créer votre application

Inscrivez-vous sur [scalingo.com](https://scalingo.com) et créez une nouvelle application. Choisissez la région la plus proche de votre communauté.

## 2. Ajouter l'extension PostgreSQL

Dans le tableau de bord de votre app, allez dans **Extensions** et ajoutez **PostgreSQL**. Scalingo provisionne une base de données et définit automatiquement la variable `DATABASE_URL`.

## 3. Définir les variables d'environnement

Dans **Environnement**, ajoutez les variables suivantes :

| Variable | Valeur |
|---|---|
| `RAILS_ENV` | `production` |
| `RAILS_MASTER_KEY` | Contenu de `config/master.key` dans votre dépôt |
| `SECRET_KEY_BASE` | Générez une valeur avec `rails secret` |

`DATABASE_URL` est déjà défini par l'extension PostgreSQL.

## 4. Connecter votre dépôt GitLab

Dans **Déploiement**, connectez votre dépôt GitLab. Scalingo déploiera automatiquement à chaque push sur votre branche principale.

Vous pouvez aussi déployer manuellement avec le [CLI Scalingo](https://doc.scalingo.com/platform/cli/start) :

```sh
git remote add scalingo git@ssh.osc-fr1.scalingo.com:<nom-de-votre-app>.git
git push scalingo main
```

## 5. Lancer les migrations et la configuration initiale

Après le premier déploiement, ouvrez un conteneur one-off :

```sh
scalingo --app <nom-de-votre-app> run bash
```

Puis exécutez :

```sh
bundle exec rails db:migrate
bundle exec rails trocos:setup
```

La tâche `trocos:setup` crée votre premier compte administrateur.

## 6. Accéder à votre application

Votre instance TrocOS est disponible à `https://<nom-de-votre-app>.osc-fr1.scalingo.io`.

## Optionnel : Domaine personnalisé

Dans **Domaines**, ajoutez votre domaine personnalisé et activez SSL. Scalingo génère automatiquement un certificat Let's Encrypt.
