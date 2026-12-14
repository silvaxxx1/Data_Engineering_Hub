# 📁 Phase 2: Setup — Chapter 5 + First Runnable SQL

Following the progressive pattern: **lesson → code**. This message delivers **three files**:
1. `lessons/05-installing-clickhouse.md`
2. `sql/01_setup.sql`
3. `data/sales_sample.csv` (scaffold — needed by later scripts)

---

# 📁 `lessons/05-installing-clickhouse.md` — Final Polished Version

```markdown
# Chapter 5 — Installing ClickHouse

> **Module 5: ClickHouse Fundamentals** · Chapter 5 of 14
> Part of the [Data Engineering Journey](../../README.md)
> 🎯 **Goal:** Get a live ClickHouse server running in **under 2 minutes**.

---

## 🗺️ Your Game Plan for This Chapter

```mermaid
flowchart LR
    A["1. Choose your<br/>environment"] --> B["2. Install<br/>(Docker / Linux / Mac)"]
    B --> C["3. Connect &<br/>verify"]
    C --> D["4. Troubleshoot<br/>common issues"]
```

---

## 1️⃣ Choosing Your Environment

Your choice of OS and install method affects **setup, stability, and performance**.

```mermaid
flowchart TD
    Start["What OS are you on?"] --> Linux["Linux"]
    Start --> Mac["macOS"]
    Start --> Win["Windows"]

    Linux --> Prod["Production: Native install<br/>⭐ gold standard"]
    Linux --> DevL["Dev: Native or Docker"]
    Mac --> DevM["Dev: Native (Homebrew) or Docker"]
    Win --> WinR["Best practice: Docker or WSL 2"]

    Prod --> Best["Best performance"]
    DevL --> Best
    DevM --> Best
    WinR --> Clean["Clean, isolated, prod-like"]
```

| Environment | Recommendation |
|---|---|
| **Production** | Native Linux — the gold standard |
| **Dev (Linux/Mac)** | Native or Docker |
| **Windows** | Docker or WSL 2 |

> 🎯 **For beginners: Docker.** It creates an isolated "bubble" and guarantees repeatability.

---

## 2️⃣ Option A: Docker (Recommended)

**Two commands:** pull the official image, then run it as a container.

```bash
# 1) Pull the official image
docker pull clickhouse/clickhouse-server

# 2) Run it as a container
docker run -d \
  --name clickhouse-server \
  -p 8123:8123 \
  -p 9000:9000 \
  clickhouse/clickhouse-server
```

### Flags Explained

| Flag | Meaning |
|---|---|
| `-d` | Run in background (detached) |
| `--name` | Give the container a handy name |
| `-p 8123:8123` | **HTTP** interface port |
| `-p 9000:9000` | **Native** connection port ← the one you'll use |

```mermaid
flowchart LR
    Host["Your Machine"] -->|8123| HTTP["HTTP / Web UI"]
    Host -->|9000| Native["Native Client<br/>← you'll use this"]
    HTTP --> Container["ClickHouse Container"]
    Native --> Container
```

> 💡 **Port 8123** = web interfaces / HTTP. **Port 9000** = native connection — how you'll interact with the DB for the next several chapters.

---

## 3️⃣ Option B: Native Linux (Debian/Ubuntu)

A standard three-step dance: add the repo, install, start the service.

```bash
# 1) Add the official repo
sudo apt-get install -y apt-transport-https ca-certificates curl
sudo curl -fsSL 'https://packages.clickhouse.com/rpm/lts/repodata/repomd.xml.key' \
  | sudo gpg --dearmor -o /usr/share/keyrings/clickhouse-keyring.gpg

# 2) Install server + client
sudo apt-get update && sudo apt-get install -y clickhouse-server clickhouse-client

# 3) Start as a system service
sudo systemctl start clickhouse-server
```

> More hands-on than Docker — but gives you **direct control**.

---

## 4️⃣ Option C: macOS (Easiest)

```bash
brew install clickhouse
```

> One simple command. Homebrew does all the heavy lifting.

---

## 5️⃣ The Moment of Truth 🎉

Open a fresh terminal and connect:

```bash
clickhouse-client
```

- Connects to your local server on **port 9000**
- Success = you see the **smiley face prompt `:)`**

```mermaid
sequenceDiagram
    participant You
    participant Client as clickhouse-client
    participant Server as ClickHouse Server
    You->>Client: clickhouse-client
    Client->>Server: connect :9000
    Server-->>Client: :)
    You->>Client: SELECT version();
    Client->>Server: query
    Server-->>You: 24.x.x ✅
```

### Verify with your first query

```sql
SELECT version();
```

→ Server responds with its version number. ✅ **Everything works.**

---

## 6️⃣ Troubleshooting Common Hiccups

| Symptom | Likely Cause | Fix |
|---|---|---|
| "Permission denied" (Linux) | Not running as root | Run with `sudo` |
| Can't connect | **Port conflict** (something else on 9000) | Change port mapping |
| Memory warnings | Machine has little RAM | Normal — ClickHouse loves memory; fine for learning |

> If you didn't get the smiley face, **don't worry** — these three cover most cases.

---

## 🧠 Key Takeaways

1. **Production** = native Linux; **dev** = Docker or native; **Windows** = Docker/WSL 2.
2. Docker = two commands (pull + run); map ports **8123** (HTTP) and **9000** (native).
3. `clickhouse-client` → smiley face `:)` = server alive.
4. `SELECT version();` = definitive confirmation.
5. Common issues: permissions (sudo), port conflicts, memory warnings.

---

## 📝 Review Questions

1. What is the recommended installation method for **production** vs **development**?
2. What do ports **8123** and **9000** each serve?
3. What is the sign that `clickhouse-client` successfully connected?
4. Which query definitively confirms your server is working?
5. Name **three** common installation problems and their fixes.

---

## 🔧 Try It: `sql/01_setup.sql`

> The runnable companion script for this chapter — verify your install, explore the system, and get oriented.

```bash
clickhouse-client --multiquery < sql/01_setup.sql
```

---

## 🔮 What's Next

> In **Chapter 6**, we master the **server and client tools** — the command center you'll use every day.

```mermaid
flowchart LR
    C5["Chapter 5<br/>Installation ✅"] --> C6["Chapter 6<br/>Server & Client Tools<br/>🔜 Next"]
```

---

[← Back to Module README](../README.md) · [Next → Chapter 6: Server & Client Tools](./06-server-and-client-tools.md)
```



