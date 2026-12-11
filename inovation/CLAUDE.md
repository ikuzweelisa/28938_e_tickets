# Project rules: eTicket innovation app

This repository is an Oracle PL/SQL capstone (INSY 8311, AUCA): the Intercity Bus
Ticketing System. The database already exists and works. Your job is the
`innovation/` app on top of it, plus a few small PL/SQL additions.

Owner: IKUZWE SHEMA ELYSEE, student ID 28938, Wednesday Group C.
PDB: `c_28938_elysee_busticket_db`. Schema owner: `elysee_admin`.

## This is an MVP for a class demo: keep everything simple

- Write simple, idiomatic NestJS CRUD: module, controller, service, and plain
  SQL in the service (or a small repository). No extra layers, patterns or
  abstractions "for later".
- Validation is basic only: `@IsString()`, `@IsNotEmpty()`, `@IsInt()`,
  `@IsArray()`, `@IsOptional()`. No custom validators, no complex rules.
  The real business rules are already in PL/SQL and the database checks them.
- No caching, queues, logging frameworks, rate limiting, pagination libraries,
  Docker files, CI, or state management libraries beyond TanStack Query.
- UI: clean and plain. Standard shadcn/ui components, no custom design system,
  no animations.
- Prefer fewer files and less code. If something is not needed for the demo,
  leave it out.

## Hard rules (never break these)

1. **Business rules stay in PL/SQL.** The API never writes to a table with
   INSERT, UPDATE or DELETE. Every write calls a procedure:
   `sp_add_trip`, `sp_add_bus`, `sp_book_online`. Reads use views or
   granted functions.
2. **The app must not get around the Phase VI rule.** On a weekday or holiday,
   the triggers deny every write with ORA-20101 or ORA-20102. That is correct.
   Show the message to the user; never retry, never work around it, never call `pkg_bt_rule.set_test_date`.
3. **Bind variables only.** Never build SQL by joining strings with user
   input. A value that cannot be bound (a sort column, for example) comes from
   a fixed whitelist in code.
4. **The API connects through a node-oracledb pool**, with credentials from
   `apps/api/.env`. Never commit `.env`, passwords or connection
   strings with passwords. `.env.example` holds placeholders such as
   `<your_password>`.
5. **No ORM.** Use node-oracledb directly through one database module.
6. **No authentication.** This is an MVP. Do not add login, JWT or users.
7. **No automated tests.** Do not add test files or test dependencies.

## Code style

- Idiomatic NestJS: one module per feature, thin controllers, services hold
  the SQL calls. DTOs with basic class-validator decorators and a global
  `ValidationPipe({ whitelist: true, transform: true })`.
- TypeScript strict mode everywhere.
- No emojis anywhere: not in UI text, code, comments, logs or commit
  messages. Use Lucide icons in the UI. Status labels are plain words such as
  "Done" or "In progress".
- Do not mention any AI tool or assistant in code, comments, docs or commit
  messages.
- Every new `.sql` file starts with this header:

```sql
-- Name       : IKUZWE SHEMA ELYSEE
-- Student ID : 28938
-- Group      : Wednesday Group C
-- Project    : Intercity Bus Ticketing System (busTicketing)
-- PDB        : c_28938_elysee_busticket_db
```

- New PL/SQL follows the existing style in `plsql/`: `%TYPE` parameters,
  error codes as named constants in `pkg_bt_const`, `RAISE_APPLICATION_ERROR`
  with a plain-English message, `SHOW ERRORS` after each object.

## Git

- Do not commit or push. The owner reviews and commits each milestone.
- If ever asked to commit: no `Co-Authored-By` trailer and no mention of any
  AI tool in the message.

## Where things are

- Tables and views: `database/ddl/`
- Procedures, functions, package: `plsql/procedures`, `plsql/functions`,
  `plsql/packages` (constants and error codes: `plsql/packages/01_pkg_bt_const.sql`)
- Phase VI rule, triggers and audit log: `plsql/triggers/`
- Roles and accounts: `plsql/security/`
- The app: `innovation/` (pnpm workspace)

You cannot reach the database. Write SQL carefully, and list for the owner
the exact scripts to run, in order, at the end of each milestone.