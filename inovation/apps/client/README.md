# E-ticket passenger portal

Passenger-facing trip search and ticket lookup UI. It shares the E-ticket theme and UI components with the admin app through `@eticket/ui`.

## Run locally

From `inovation/`:

```bash
pnpm install
pnpm dev:client
```

This UI-only milestone does not call the API and contains no sample trips or ticket records. Search and lookup forms show a clear not-connected state until live API integration is added.

## Build

```bash
pnpm build:client
```
