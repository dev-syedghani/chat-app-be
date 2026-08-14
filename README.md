<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0A0E27,50:0D9488,100:2563EB&height=200&section=header&text=Nuro%20API&fontSize=48&fontColor=ffffff&fontAlignY=38&desc=Real-Time%20Multi-Room%20Chat%20%C2%B7%20Rails%208%20API&descSize=18&descAlignY=58&descColor=99F6E4" width="100%" />

<br/>

[![Rails Version](https://img.shields.io/badge/Rails-8.1.3-CC0000?style=for-the-badge&logo=ruby-on-rails&logoColor=white)](https://rubyonrails.org/)
[![Ruby Version](https://img.shields.io/badge/Ruby-3.3.11-CC0000?style=for-the-badge&logo=ruby&logoColor=white)](https://www.ruby-lang.org/)
[![Database](https://img.shields.io/badge/PostgreSQL-Active-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![AWS](https://img.shields.io/badge/AWS-SNS%20%C2%B7%20SQS%20%C2%B7%20DynamoDB-FF9900?style=for-the-badge&logo=amazonaws&logoColor=white)](https://aws.amazon.com/)

<br/>

> *An API-only Rails backend powering channels, private DMs, and live notifications — with an AWS fan-out pipeline that degrades gracefully to console logging when no AWS credentials are configured.*

</div>

---

## 🛠️ Tech Stack & Architecture

| Layer | Technology | Role |
| :--- | :--- | :--- |
| **Backend Framework** | `Ruby on Rails 8.1.3 (API mode)` | Auth, channels, DMs, notifications |
| **Database** | `PostgreSQL` | Users, channels, messages, notifications |
| **Real-time Pipeline** | `ActionCable` (Puma, Solid Cable adapter) | WebSocket broadcast of new messages & unread counts |
| **Auth** | `bcrypt` (`has_secure_password`) | Stateless token auth — no cookies/sessions |
| **Job Queue** | `SolidQueue` | Async notification, archival & SNS/SQS work |
| **Event Fan-out** | `aws-sdk-sns` + `aws-sdk-sqs` | Offline-user notification delivery |
| **Message Archive** | `aws-sdk-dynamodb` | Write-behind durable message log |
| **CORS** | `rack-cors` | Cross-origin access for the Vite frontend |

---

## ✨ Key Features

### 🔐 Stateless Token Auth
Register/login issue an opaque `token` stored client-side and sent as `Authorization: Bearer <token>` on every request — no sessions, no CSRF dance, trivially usable from a WebSocket query param too.

### 💬 Channels + Private DMs on One Polymorphic Model
`Message belongs_to :conversation, polymorphic: true` — the same model, the same broadcast path, and the same archive job serve both public **Channels** and 1:1 **DirectConversations**.

### 📡 Live Delivery Over ActionCable
`RoomChannel` streams to per-room keys (`channel_<id>` / `dm_<id>`) so every connected client sees new messages instantly, plus a lightweight in-memory presence registry to know who's online in a room.

### ☁️ AWS Fan-out Pipeline (mock-safe locally)
Every new message triggers three independent, decoupled paths:

```
Message#create
    ├──▶ ActionCable.server.broadcast   → instant delivery to connected clients
    ├──▶ EnqueueNotificationJob → SNS.publish → SQS → NotificationProcessorJob
    │        (creates Notification rows + broadcasts unread counts)
    └──▶ ArchiveMessageJob → DynamoDB put_item (durable message archive)
```

**No `AWS_REGION` set?** Every job logs its payload to the console and, for
notifications, creates the row in-process instead of round-tripping through
SNS/SQS — full functionality with zero AWS setup for local dev.

---

## 🔄 API Routes

| Method | Path | Description |
| :--- | :--- | :--- |
| `POST` | `/auth/register` | Create a user → `{ token, user }` |
| `POST` | `/auth/login` | Authenticate → `{ token, user }` |
| `GET` | `/auth/me` | Current user from bearer token |
| `GET` | `/users` | List/search users (to start a DM) |
| `GET` `POST` | `/channels` | List / create channels |
| `GET` | `/channels/:id` | Show a channel |
| `POST` | `/channels/:id/join` | Join a channel |
| `GET` `POST` | `/channels/:id/messages` | List / send channel messages |
| `GET` `POST` | `/direct_conversations` | List / create DM threads |
| `GET` | `/direct_conversations/:id` | Show a DM thread |
| `GET` `POST` | `/direct_conversations/:id/messages` | List / send DM messages |
| `GET` | `/notifications` | List current user's notifications |
| `PATCH` | `/notifications/:id/mark_read` | Mark one notification read |
| `POST` | `/notifications/mark_all_read` | Mark all notifications read |
| `WS` | `/cable?token=<token>` | ActionCable endpoint |

---

## 🚀 Getting Started

### Prerequisites

* **Ruby:** `3.3.11` (see `.ruby-version`)
* **Database:** `PostgreSQL`, reachable at `127.0.0.1:5432` as `postgres` / `postgres` (see `config/database.yml`, or export `DATABASE_URL`)
* **Dependency Manager:** `Bundler`

### Setup & Infrastructure Provisioning

```bash
bundle install
bin/rails db:create db:migrate db:seed
```

`db:seed` creates three demo users — `alice` / `bob` / `charlie`, all with
password **`password`** — and two demo channels (`general`, `random`).

### Execution

```bash
bin/rails server -p 3000
```

*The API binds to `http://localhost:3000`. If that port is taken, pass a
different `-p` and update the matching proxy targets in
`../frontend/vite.config.js`.*

### Test Execution

```bash
bin/rails test
```

---

## ☁️ AWS Configuration (optional)

Unset by default — every job below falls back to console logging /
in-process notification creation. Set these to wire up the real pipeline:

| Variable | Used by |
| :--- | :--- |
| `AWS_REGION` | All AWS SDK clients |
| `SNS_TOPIC_ARN` | `EnqueueNotificationJob` |
| `SQS_QUEUE_URL` | `NotificationProcessorJob` |
| `DYNAMODB_TABLE_NAME` | `ArchiveMessageJob` (defaults to `chat_message_archive`) |

See `Project3_Chat_App.md` at the repo root for the full SNS→SQS topology,
IAM policy snippets, and provisioning commands.

---

## 📈 Scaling Note

`RoomChannel`'s presence tracking (`@@presence`) is an in-memory
`Hash`/`Set` — single-instance only. For a multi-instance deployment,
back it with Redis (`$redis.sadd` / `srem` / `smembers`) and switch
`config/cable.yml` to the Redis adapter.

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:2563EB,50:0D9488,100:0A0E27&height=120&section=footer&fontSize=1" width="100%" />
