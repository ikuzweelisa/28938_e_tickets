# E-ticket passenger portal

Passenger-facing trip search and ticket lookup UI. It shares the E-ticket theme and UI components with the admin app through `@eticket/ui`.

## Run locally

From `inovation/`:

```bash
pnpm install
cp apps/client/.env.example apps/client/.env
pnpm dev:api
pnpm dev:client
```

Run the API and the client in separate terminals. Passengers can search trips, book a ticket, find it by number, and download it as a PDF with a QR code.

## Build

```bash
pnpm build:client
```
