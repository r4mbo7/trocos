# Configuration OAuth

TrocOS supporte la connexion avec GitHub, Discord et Slack en plus de l'email et du mot de passe. Les boutons OAuth n'apparaissent que si les identifiants correspondants sont configurés — l'application fonctionne parfaitement avec uniquement email/mot de passe.

## Comment ça fonctionne

Les identifiants OAuth sont stockés dans les credentials chiffrés de Rails. Exécutez `bin/rails credentials:edit` pour ouvrir le fichier de credentials, puis ajoutez vos clés.

Le format de l'URL de callback pour tous les fournisseurs est :

```
https://votre-domaine.com/auth/FOURNISSEUR/callback
```

Où `FOURNISSEUR` est `github`, `discord` ou `slack`.

---

## GitHub

### 1. Créer une GitHub OAuth App

Allez dans **GitHub → Paramètres → Developer settings → OAuth Apps → New OAuth App**.

Remplissez :
- **Application name** : TrocOS (ou le nom de votre communauté)
- **Homepage URL** : `https://votre-domaine.com`
- **Authorization callback URL** : `https://votre-domaine.com/auth/github/callback`

Sauvegardez votre **Client ID** et **Client Secret**.

### 2. Ajouter les credentials

```sh
bin/rails credentials:edit
```

Ajoutez :

```yaml
github:
  client_id: votre_client_id
  client_secret: votre_client_secret
```

---

## Discord

### 1. Créer une application Discord

Allez sur le [portail développeur Discord](https://discord.com/developers/applications) et cliquez sur **New Application**.

Sous **OAuth2 → Redirects**, ajoutez :

```
https://votre-domaine.com/auth/discord/callback
```

Notez votre **Client ID** et **Client Secret** depuis l'onglet OAuth2.

Scopes requis : `identify`, `email`

### 2. Ajouter les credentials

```sh
bin/rails credentials:edit
```

Ajoutez :

```yaml
discord:
  client_id: votre_client_id
  client_secret: votre_client_secret
```

---

## Slack

### 1. Créer une Slack App

Allez sur [api.slack.com/apps](https://api.slack.com/apps) et cliquez sur **Create New App → From scratch**.

Sous **OAuth & Permissions → Redirect URLs**, ajoutez :

```
https://votre-domaine.com/auth/slack/callback
```

Scopes requis (sous **User Token Scopes**) : `openid`, `email`, `profile`

Sauvegardez votre **Client ID** et **Client Secret**.

### 2. Ajouter les credentials

```sh
bin/rails credentials:edit
```

Ajoutez :

```yaml
slack:
  client_id: votre_client_id
  client_secret: votre_client_secret
```

---

## Vérification

Après avoir redémarré l'application, la page de connexion affichera les boutons OAuth pour chaque fournisseur configuré. Si les credentials d'un fournisseur sont manquants ou invalides, son bouton n'apparaîtra pas — c'est intentionnel et sécurisé.
