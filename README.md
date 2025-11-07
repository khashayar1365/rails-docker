# Rails + Docker (Rancher Desktop) + VS Code Dev Container

A reproducible Ruby on Rails development environment that runs **entirely in Docker** (via **Rancher Desktop** on Windows), with **VS Code** Dev Containers for a smooth IDE experience. No Ruby/Postgres needs to be installed on Windows.

---

## 🚀 What’s included
- Ruby **3.3** (Debian slim)
- PostgreSQL **16** (containerized)
- Project-local Bundler path (`vendor/bundle`) to avoid permission issues
- VS Code **Dev Container** integration
- Debugging via **rdbg**
- Works with **Rancher Desktop** (Docker-compatible CLI)

---

## 🧰 Prerequisites
- **Rancher Desktop** with Docker CLI enabled  
  Check:
  ```bash
  docker --version
  docker compose version
  ```
- **VS Code** + extensions:
  - Dev Containers (Remote – Containers)
  - Ruby LSP (Shopify)
  - VSCode rdbg (Koichi Sasada)

> Windows only: You do **not** need WSL or local Ruby/Postgres.

---

## 📦 Project Layout
```
.
├── Dockerfile
├── docker-compose.yml
├── .devcontainer/
│   └── devcontainer.json
├── .vscode/
│   └── launch.json
├── app/ ...
├── config/
│   └── database.yml
├── Gemfile
├── Gemfile.lock
└── vendor/
    └── bundle/          # local gem installs (ignored in .gitignore)
```

---

## ▶️ Getting Started

### 1) Build images
```bash
docker compose build
```

### 2) Start services
```bash
docker compose up
```
- Rails: http://localhost:3000  
- Postgres: runs as Docker service `db`, port `5432`

### 3) If you haven’t created the Rails app yet
Open a shell in the web container:
```bash
docker compose run --rm web bash
```
Inside the container:
```bash
gem install rails -N
rails new . --database=postgresql --skip-test
bundle config set --local path 'vendor/bundle'
bundle config set --local user_home '.bundle'
bundle lock --add-platform x86_64-linux
bundle install
```

Update `config/database.yml`:
```yaml
default: &default
  adapter: postgresql
  encoding: unicode
  host: db
  username: postgres
  password: postgres
  pool: 10

development:
  <<: *default
  database: app_development

test:
  <<: *default
  database: app_test
```

Create DB and run migrations:
```bash
bin/rails db:create db:migrate
```

Exit and restart:
```bash
exit
docker compose up
```

---

## 🧑‍💻 Develop with VS Code (Dev Container)
1. Open the project in VS Code.
2. **F1** → `Dev Containers: Reopen in Container`.
3. VS Code attaches to the `web` service and runs `bundle install`.

### Debugging
Use **Run and Debug** → **Rails Server (rdbg)**.  
Listens on port 3000; set breakpoints in Ruby files.

---

## 🧪 Common Commands
Run in a **host shell** from project root:
```bash
docker compose up          # start services
docker compose up -d       # detached mode
docker compose down        # stop services
docker compose build --no-cache  # rebuild image
docker compose run --rm web bash # open shell in web container
```

Rails tasks:
```bash
docker compose run --rm web bash -lc "bin/rails db:migrate"
```

---

## 🗄️ Database Tips
Connect from host:
```bash
docker exec -it rails-docker-db-1 psql -U postgres
```

Backup DB:
```bash
docker exec rails-docker-db-1 pg_dump -U postgres app_development > backup.sql
```

Restore DB:
```bash
type backup.sql | docker exec -i rails-docker-db-1 psql -U postgres -d app_development
```

---

## ♻️ Reset / Clean Slate
```bash
docker compose down -v
docker compose build --no-cache
docker compose up
```

---

## 🐞 Troubleshooting
- **psych build error** → Ensure `libyaml-dev` and `pkg-config` are installed (Dockerfile includes them).
- **Bundler path issues** → Use `vendor/bundle` and `.bundle` inside project.
- **Port conflicts** → Change `docker-compose.yml` port mapping.
- **VPN issues** → Check Rancher Desktop networking mode.

---

## ✅ What’s committed vs ignored
- **Committed**: `Dockerfile`, `docker-compose.yml`, `.devcontainer/devcontainer.json`, `.vscode/launch.json`, app source.
- **Ignored**: `vendor/bundle`, `tmp`, `log`, caches, and secrets.

---

## 🔐 Secrets
Do not commit:
- `config/master.key`
- `.env*`
- `.kamal/secrets`

---

## 📜 License
Internal use – customize as needed.
```

---

✅ **Next: `.gitignore` for Rails + Docker**

Here’s a recommended `.gitignore`:

```gitignore
# Ignore bundler installs
/vendor/bundle
/.bundle

# Ignore Rails temp files
/log/*
/tmp/*
!/log/.keep
!/tmp/.keep

# Ignore PID files
*.pid

# Ignore byebug history
.byebug_history

# Ignore node modules (if using JS bundling)
/node_modules

# Ignore coverage reports
/coverage

# Ignore Rails credentials
/config/master.key
/config/credentials.yml.enc

# Ignore dotenv files
.env
.env.*

# Ignore Docker volumes (if accidentally created)
/db_data
/bundle_cache

# Ignore VS Code settings (optional)
/.vscode/*
!.vscode/launch.json

# Ignore Dev Container cache
.devcontainer/.cache
