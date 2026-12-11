# E-ticket admin

Admin interface for the intercity bus ticketing system.

## Run locally

From `inovation/`:

```bash
pnpm install
cp apps/admin/.env.example apps/admin/.env
pnpm dev:admin
```

The app calls `/api` by default. In development, Vite forwards those requests to `http://localhost:3000`; set `VITE_API_PROXY` to change the API host. For a production build, set `VITE_API_URL` to the deployed API origin.

## Build

```bash
pnpm build:admin
```
