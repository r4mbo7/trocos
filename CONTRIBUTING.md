# Contributing to TrocOS

Thanks for your interest in contributing to TrocOS!

## Setup

1. Fork and clone the repo
2. Install dependencies:

```sh
bin/setup
```

3. Start PostgreSQL (via Docker or locally):

```sh
docker run -d --name trocos_postgres \
  -e POSTGRES_USER=trocos \
  -e POSTGRES_PASSWORD=trocos \
  -e POSTGRES_DB=trocos_development \
  -p 5432:5432 postgres:16
```

4. Create the database and run migrations:

```sh
bin/rails db:create db:migrate db:seed
```

5. Run tests:

```sh
bin/rails test
```

## Pull Requests

- Keep PRs focused on a single change
- Add tests for new features and bug fixes
- Follow existing code style and conventions
- Update translations (EN and FR) if adding user-facing strings

## Reporting Issues

Open an issue with steps to reproduce the problem.

## License

By contributing, you agree that your contributions will be licensed under AGPL-3.0.
