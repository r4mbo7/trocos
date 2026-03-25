# Deploy on Heroku

Heroku is a well-established PaaS that makes deploying TrocOS straightforward. It handles PostgreSQL, SSL, and deployments from your Git repository.

## 1. Create your app

Sign up at [heroku.com](https://heroku.com) and create a new application from the dashboard or the CLI:

```sh
heroku create <your-app-name>
```

## 2. Add Heroku Postgres

```sh
heroku addons:create heroku-postgresql:essential-0 --app <your-app-name>
```

This provisions a PostgreSQL database and sets `DATABASE_URL` automatically.

## 3. Set config vars

```sh
heroku config:set RAILS_ENV=production --app <your-app-name>
heroku config:set RAILS_MASTER_KEY=$(cat config/master.key) --app <your-app-name>
heroku config:set SECRET_KEY_BASE=$(rails secret) --app <your-app-name>
```

## 4. Deploy

Connect your GitLab or GitHub repo from the Heroku dashboard (Settings → Deploy), or push directly:

```sh
heroku git:remote --app <your-app-name>
git push heroku main
```

## 5. Run migrations and setup

```sh
heroku run bash --app <your-app-name>
```

Then:

```sh
bundle exec rails db:migrate
bundle exec rails trocos:setup
```

The `trocos:setup` task creates your first admin account.

## 6. Open your app

```sh
heroku open --app <your-app-name>
```

Your TrocOS instance is live at `https://<your-app-name>.herokuapp.com`.

## Optional: Custom domain

```sh
heroku domains:add www.example.com --app <your-app-name>
heroku certs:auto:enable --app <your-app-name>
```

Heroku provisions a Let's Encrypt certificate automatically when SSL ACM is enabled.
