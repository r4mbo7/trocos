# Deploy on Scalingo

Scalingo is a French PaaS that's a good fit for TrocOS deployments targeting European communities. It handles PostgreSQL, SSL, and scaling automatically.

## 1. Create your app

Sign up at [scalingo.com](https://scalingo.com) and create a new application. Choose the region closest to your community.

## 2. Add the PostgreSQL add-on

In your app's dashboard, go to **Add-ons** and add **PostgreSQL**. Scalingo will provision a database and set a `DATABASE_URL` environment variable automatically.

## 3. Set environment variables

In **Environment**, add the following:

| Variable | Value |
|---|---|
| `RAILS_ENV` | `production` |
| `RAILS_MASTER_KEY` | Contents of `config/master.key` from your repo |
| `SECRET_KEY_BASE` | Run `rails secret` to generate a value |

`DATABASE_URL` is already set by the PostgreSQL add-on.

## 4. Connect your GitLab repo

In **Deployment**, connect your GitLab repository. Scalingo will deploy automatically on every push to your default branch.

Alternatively, deploy manually with the [Scalingo CLI](https://doc.scalingo.com/platform/cli/start):

```sh
git remote add scalingo git@ssh.osc-fr1.scalingo.com:<your-app-name>.git
git push scalingo main
```

## 5. Run migrations and setup

After the first deploy, open a one-off container:

```sh
scalingo --app <your-app-name> run bash
```

Then run:

```sh
bundle exec rails db:migrate
bundle exec rails trocos:setup
```

The `trocos:setup` task creates your first admin account.

## 6. Open your app

Your TrocOS instance is live at `https://<your-app-name>.osc-fr1.scalingo.io`.

## Optional: Custom domain

In **Domains**, add your custom domain and enable SSL. Scalingo provisions a Let's Encrypt certificate automatically.
