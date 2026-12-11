# E-ticket API

NestJS API for the E-ticket ticketing system. The API connects as `elysee_admin` and sends writes only through PL/SQL procedures.

## Setup

From `inovation/`:

```bash
pnpm install
cp apps/api/.env.example apps/api/.env
```

Set `DB_PASSWORD` and `DB_CONNECT_STRING` in `apps/api/.env`, then run:

```bash
pnpm dev:api
```

## Endpoints

- `GET /routes` — route fares from `vw_route_fares`
- `GET /trips` — trip load from `vw_trip_load`
- `GET /trips/search?origin=...&destination=...&sortBy=DEPARTURE` — search via `fn_search_trips`; sort options are `DEPARTURE`, `SEATS`, and `FARE`
- `POST /trips` — calls `sp_add_trip`
- `POST /buses` — calls `sp_add_bus`
- `GET /tickets` — ticket details from `vw_ticket_details`
- `POST /tickets/online` — calls `sp_book_online`

The trip request uses `busId`, `routeId`, and `departureTime` (`YYYY-MM-DDTHH:mm`). Bus creation uses `plateNo`, `busTypeId`, and `companyId`. Online booking uses `tripId` and `customerName`.

Database procedure failures are returned to the caller, including Phase VI restriction messages. The API does not retry or bypass them.
