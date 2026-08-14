# Chat App — API (Rails)

Rails 8.1 API-only backend for the Nuro chat app: auth, channels, direct
messages, notifications, and real-time updates over ActionCable. Optional
AWS integration (SNS → SQS for notification fan-out, DynamoDB for message
archiving) — all AWS calls are mocked/logged locally when AWS env vars are
unset.

## Stack

- Ruby 3.3.11 / Rails 8.1.3 (API mode)
- PostgreSQL
- ActionCable (Puma, Solid Cable adapter)
- bcrypt (`has_secure_password`) for auth
- aws-sdk-sns / aws-sdk-sqs / aws-sdk-dynamodb (optional, mocked if unconfigured)

## Prerequisites

- Ruby 3.3.11 (see `.ruby-version`)
- PostgreSQL running locally, reachable with user `postgres` / password `postgres`
  on `127.0.0.1:5432` (see `config/database.yml`; override via `DATABASE_URL`)
- Bundler (`gem install bundler` if not already available)

## Setup

```bash
bundle install
bin/rails db:create db:migrate
```

## Running

```bash
bin/rails server -p 3000
```

The API listens on `http://localhost:3000`. If port 3000 is taken, pass a
different `-p` and update the frontend's Vite proxy targets in
`../frontend/vite.config.js` to match.

## Auth

Token-based auth, no sessions/cookies. Clients send:

```
Authorization: Bearer <token>
```

`token` is returned from `/auth/register` and `/auth/login` and should be
stored client-side (e.g. `localStorage`).

## API Routes

| Method | Path | Description |
|---|---|---|
| POST | `/auth/register` | Create a user, returns `{ token, user }` |
| POST | `/auth/login` | Authenticate, returns `{ token, user }` |
| GET | `/auth/me` | Current user from bearer token |
| GET | `/users` | List/search users (for starting DMs) |
| GET, POST | `/channels` | List / create channels |
| GET | `/channels/:id` | Show a channel |
| POST | `/channels/:id/join` | Join a channel |
| GET, POST | `/channels/:id/messages` | List / send messages in a channel |
| GET, POST | `/direct_conversations` | List / create DM threads |
| GET | `/direct_conversations/:id` | Show a DM thread |
| GET, POST | `/direct_conversations/:id/messages` | List / send DM messages |
| GET | `/notifications` | List current user's notifications |
| PATCH | `/notifications/:id/mark_read` | Mark one notification read |
| POST | `/notifications/mark_all_read` | Mark all notifications read |
| WS | `/cable` | ActionCable endpoint (`?token=<token>`) |

## Real-time (ActionCable)

Clients connect to `ws://localhost:3000/cable?token=<token>` and subscribe
to `RoomChannel` with a `stream_key` of `channel_<id>` or `dm_<id>`. New
messages broadcast to that stream; per-user notification counts broadcast
to `user_<id>`.

## AWS integration (optional, local-safe)

Set these env vars to enable real AWS calls; if unset, jobs log to the
console and notifications are created in-process instead:

```
AWS_REGION
SNS_TOPIC_ARN
SQS_QUEUE_URL
DYNAMODB_TABLE_NAME   # defaults to chat_message_archive
```

- `EnqueueNotificationJob` — publishes offline-recipient notifications to SNS
- `NotificationProcessorJob` — polls SQS and creates `Notification` records
- `ArchiveMessageJob` — writes each message to DynamoDB

## Scaling note

`RoomChannel`'s in-memory presence tracking (`@@presence`) is
single-instance only. For multi-instance deployment, replace it with
Redis-backed presence and switch `config/cable.yml` to the Redis adapter
(see `Project3_Chat_App.md` in the repo root for the snippet).

## Tests

```bash
bin/rails test
```
