# dlearning API

Express API with a Neon Postgres database, run with Docker.

| | Development | Production |
|---|---|---|
| Compose file | `docker-compose.dev.yml` | `docker-compose.prod.yml` |
| Settings | `.env.development` | `.env.production` |
| Containers | app + Neon Local | app only |
| `DATABASE_URL` | `postgres://neon:npg@neon-local:5432/neondb` | `postgresql://...neon.tech/neondb?sslmode=require` |
| Database | temporary Neon branch | Neon Cloud |

## Development

You need Docker, a Neon API key and your Neon project ID.

1. Create your settings file (skip this if you already have one):

   ```bash
   cp .env.development.example .env.development
   ```

2. Fill in `NEON_API_KEY`, `NEON_PROJECT_ID`, `ARCJET_KEY` and `JWT_SECRET`. The file says where to find each one. If your database isn't called `neondb`, change the name in `DATABASE_URL`.

3. Start everything:

   ```bash
   npm run docker:dev
   ```

4. Open http://localhost:3000 in a browser. Arcjet blocks `curl`.

5. Stop with `Ctrl+C`, then remove the containers:

   ```bash
   npm run docker:dev:down
   ```

On each start:

- Neon Local creates a new branch, copied from `PARENT_BRANCH_ID` or your default branch.
- Pending migrations run on that branch.
- The app starts, and restarts when you edit `src/`.

Stopping deletes the branch and everything you changed in it. If Docker is killed instead of stopped, delete the leftover branch in the Neon console.

A branch copies its parent's data. If the parent holds real users, set `PARENT_BRANCH_ID` to a branch without them.

Neon Local prints the branch's database password in its logs, and that can be the same as the parent's. Don't share those logs.

`npm run dev` without Docker still reads `.env`, so it uses whichever database is set there.

### Changing the database schema

Edit `src/models/`, then generate a migration:

```bash
npm run db:generate
```

Restart the dev containers to apply it.

## Production

1. On the server, create the settings file and fill it in:

   ```bash
   cp .env.production.example .env.production
   ```

   You can instead set `DATABASE_URL`, `ARCJET_KEY` and `JWT_SECRET` as environment variables in your host or CI. They take priority over the file. The deploy stops if one is missing.

2. Apply pending migrations. This changes the production database:

   ```bash
   npm run docker:prod:migrate
   ```

3. Build and start:

   ```bash
   npm run docker:prod
   ```

4. Put an HTTPS reverse proxy (Caddy, Nginx) in front of `127.0.0.1:3000`. Login cookies are HTTPS-only in production. The proxy must overwrite `X-Forwarded-For` with the visitor's IP, because Arcjet needs it for rate limiting.

Read the logs, which are kept in a Docker volume:

```bash
docker exec dlearning-prod-app-1 tail -f logs/combined.log
```

## How the database switches

The code is the same in both environments. Only the variables change:

- `DATABASE_URL` says which database to use.
- `NEON_LOCAL_FETCH_ENDPOINT` is set only in development. It makes `src/config/database.js` send queries to the Neon Local container. Without it, the driver connects to Neon Cloud.

`.env.development` and `.env.production` contain secrets and are ignored by Git and Docker. Only the `.example` files should be committed.
