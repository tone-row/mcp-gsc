# Google Search Console MCP Server for SEOs

A Model Context Protocol (MCP) server that connects [Google Search Console](https://search.google.com/search-console/about) (GSC) to AI assistants, allowing you to analyze your SEO data through natural language conversations. Works with **Claude Desktop**, **Cursor**, **Codex CLI**, **Gemini CLI**, **Antigravity**, and any other MCP-compatible client.

> **Prefer zero setup?** There's also a hosted version of this MCP server with one-click Google sign-in, no Python, no terminal, and added GA4 tools — works in Claude.ai, ChatGPT, Cursor, Claude Desktop, and any MCP client.
> → [**Advanced GSC MCP (hosted)**](https://www.advancedgsc.com/mcp?utm_source=github&utm_medium=readme&utm_campaign=mcp-gsc&utm_content=hero-callout) · starts at $12/mo during the founding cohort.

---

## What's New

### [0.3.2] — April 2026
- **OAuth browser flow fixed for uvx** — removed the `isatty` block that prevented the browser login window from opening when running as an MCP subprocess on macOS. OAuth now works out of the box with `uvx`, no manual terminal run needed.
- **`get_capabilities` tool added** — call this to get a full list of available tools and current auth status in one shot. Useful when your AI assistant isn't sure what tools are available.
- **Better auth error messages** — all tools now tell you exactly what to do when credentials are missing or expired.

---

## What Can This Do?

**Property Management**
- See all your GSC properties in one place
- Get verification details and ownership information
- Add or remove properties from your account

**Search Analytics & Reporting**
- Discover which queries bring visitors to your site
- Track impressions, clicks, and click-through rates
- Analyze performance trends and compare time periods
- Visualize data with charts created by your AI assistant

**URL Inspection & Indexing**
- Check if specific pages have indexing problems
- See when Google last crawled your pages
- Inspect multiple URLs at once to identify patterns

**Sitemap Management**
- View all sitemaps and their status
- Submit new sitemaps
- Check for errors or warnings

---

## Available Tools

| Tool | What It Does | What You Need to Provide |
|------|-------------|--------------------------|
| `get_capabilities` | Lists all tools and shows auth status — call this first if unsure | Nothing |
| `list_properties` | Shows all your GSC properties | Nothing |
| `get_site_details` | Details about a specific site | Site URL |
| `get_search_analytics` | Top queries and pages with clicks, impressions, CTR, position | Site URL, time period |
| `get_performance_overview` | Summary of site performance | Site URL, time period |
| `compare_search_periods` | Compare performance between two time periods | Site URL, two date ranges |
| `get_search_by_page_query` | Search terms driving traffic to a specific page | Site URL, page URL |
| `get_advanced_search_analytics` | Analytics with filters by country, device, query, page | Site URL |
| `inspect_url_enhanced` | Detailed crawl/index status for a URL | Site URL, page URL |
| `batch_url_inspection` | Inspect up to 10 URLs at once | Site URL, list of URLs |
| `check_indexing_issues` | Check multiple URLs for indexing problems | Site URL, list of URLs |
| `get_sitemaps` | Lists all sitemaps for a site | Site URL |
| `list_sitemaps_enhanced` | Detailed sitemap info including errors and warnings | Site URL |
| `manage_sitemaps` | Submit or delete sitemaps | Site URL, action |
| `reauthenticate` | Re-run the OAuth browser login (switch accounts) | Nothing |

*Ask your AI assistant to "call get_capabilities" for the full list of all 20 tools.*

---

<div align="center">
  <a href="https://www.advancedgsc.com/mcp?utm_source=github&utm_medium=readme&utm_campaign=mcp-gsc&utm_content=banner">
    <img src="assets/mcp-banner.jpg" alt="Skip setup — try the hosted MCP server with one-click Google sign-in. Works in ChatGPT and Claude web. Includes GA4 and advanced SEO tools." width="800" style="margin: 20px 0; border-radius: 8px;">
  </a>
</div>

---

## Getting Started

### Step 1 — Set Up Google API Credentials

You need credentials before configuring any client. Pick one method:

#### Option A — OAuth (Recommended — uses your own Google account)

1. Go to [Google Cloud Console](https://console.cloud.google.com/) and create or select a project
2. [Enable the Search Console API](https://console.cloud.google.com/apis/library/searchconsole.googleapis.com)
3. Go to [Credentials](https://console.cloud.google.com/apis/credentials) → Create Credentials → **OAuth client ID**
4. Configure the OAuth consent screen, select **Desktop app**, click Create
5. Download the JSON file — save it somewhere permanent (e.g. `~/Documents/client_secrets.json`)

On first use, a browser window will open asking you to sign in to your Google account. After that, the token is saved and no browser interaction is needed again.

#### Option B — Service Account (For automation or team use)

1. Go to [Google Cloud Console](https://console.cloud.google.com/) and create or select a project
2. [Enable the Search Console API](https://console.cloud.google.com/apis/library/searchconsole.googleapis.com)
3. Go to [Credentials](https://console.cloud.google.com/apis/credentials) → Create Credentials → **Service Account**
4. Go to the Keys tab → Add Key → Create new key → JSON → Download
5. Save the file somewhere permanent (e.g. `~/Documents/service_account.json`)
6. Add the service account email to your GSC property: Search Console → Settings → Users and permissions → Add user → Full access

#### 🎥 Watch the step-by-step setup tutorial for this section

<div align="center">
  <a href="https://www.youtube.com/watch?v=vhIOoD7B8Ow">
    <img src="assets/new-video-thumbnail.jpg" alt="GSC MCP Server Installation Guide 2026" width="600" style="margin: 20px 0; border-radius: 8px;">
  </a>
</div>

*Updated 2026 — covers the full installation process using the new uvx method, from setting up your Google credentials to your first successful query.*

---

### Step 2 — Installation

#### Option A — uvx (Recommended)

No cloning, no Python installation, no virtual environments. `uvx` downloads and runs the server automatically and keeps it up to date.

**Install uv** — open Terminal and run all three commands in order:

```bash
# 1. Download and install
curl -LsSf https://astral.sh/uv/install.sh | sh

# 2. Activate in the current Terminal session
source $HOME/.local/bin/env

# 3. Make it permanent for all future sessions
echo 'source $HOME/.local/bin/env' >> ~/.zshrc
```

Verify:
```bash
uv --version
```

> **Why all three commands?** The installer puts `uv` in `~/.local/bin`, but your already-open Terminal session doesn't know about that folder yet. Step 2 activates it immediately. Step 3 ensures every future Terminal window has it automatically.

Now configure your AI client:

---

**Claude Desktop**

Config file: `~/Library/Application Support/Claude/claude_desktop_config.json`

OAuth:
```json
{
  "mcpServers": {
    "gscServer": {
      "command": "/FULL/PATH/TO/uvx",
      "args": ["mcp-search-console"],
      "env": {
        "GSC_OAUTH_CLIENT_SECRETS_FILE": "/full/path/to/client_secrets.json"
      }
    }
  }
}
```

Service Account:
```json
{
  "mcpServers": {
    "gscServer": {
      "command": "/FULL/PATH/TO/uvx",
      "args": ["mcp-search-console"],
      "env": {
        "GSC_CREDENTIALS_PATH": "/full/path/to/service_account.json",
        "GSC_SKIP_OAUTH": "true"
      }
    }
  }
}
```

---

**Cursor**

Config file: `~/.cursor/mcp.json`

OAuth:
```json
{
  "mcpServers": {
    "gscServer": {
      "command": "/FULL/PATH/TO/uvx",
      "args": ["mcp-search-console"],
      "env": {
        "GSC_OAUTH_CLIENT_SECRETS_FILE": "/full/path/to/client_secrets.json"
      }
    }
  }
}
```

---

**Codex CLI**

Config file: `~/.codex/config.toml`

OAuth:
```toml
[mcp_servers.gscServer]
command = "/FULL/PATH/TO/uvx"
args = ["mcp-search-console"]
enabled = true
env = { GSC_OAUTH_CLIENT_SECRETS_FILE = "/full/path/to/client_secrets.json" }
```

Service Account:
```toml
[mcp_servers.gscServer]
command = "/FULL/PATH/TO/uvx"
args = ["mcp-search-console"]
enabled = true
env = { GSC_CREDENTIALS_PATH = "/full/path/to/service_account.json", GSC_SKIP_OAUTH = "true" }
```

---

> **Finding your uvx path:** Run `which uvx` in Terminal after installing uv. On macOS it is typically `/Users/YOUR_NAME/.local/bin/uvx`. Replace `/FULL/PATH/TO/uvx` in the configs above with that path.
>
> **Why the full path?** GUI apps like Claude Desktop and Cursor launch without reading your shell config (`~/.zshrc`), so they don't know about `~/.local/bin`. Using the full path guarantees it works regardless of how the app is launched. If you see a `spawn uvx ENOENT` error, this is the fix.

After saving the config, **fully quit the app (`Cmd+Q`) and reopen it**.

For OAuth: on first use, a browser window will open automatically for login. After that, the token is cached and you won't be asked again.

---

#### Option B — Clone (Advanced)

**Prefer a video walkthrough for this method?** The tutorial below covers the clone install path step by step — virtual environment setup, dependencies, and config:

<div align="center">
  <a href="https://youtu.be/PCWsK5BgSd0">
    <img src="https://i.ytimg.com/vi/PCWsK5BgSd0/maxresdefault.jpg" alt="Google Search Console API Setup Tutorial" width="600" style="margin: 20px 0; border-radius: 8px;">
  </a>
</div>

Use this if you want to modify the code or run a specific local version. This method uses the video tutorial above for the credential setup steps.

**Clone the repo:**
```bash
git clone https://github.com/AminForou/mcp-gsc.git
cd mcp-gsc
```

Or download the ZIP from the green Code button at the top of this page and unzip it.

**Set up the environment:**
```bash
uv venv .venv
uv pip install -r requirements.txt
```

**Configure your AI client** (Claude Desktop example):

OAuth:
```json
{
  "mcpServers": {
    "gscServer": {
      "command": "/full/path/to/mcp-gsc/.venv/bin/python",
      "args": ["/full/path/to/mcp-gsc/gsc_server.py"],
      "env": {
        "GSC_OAUTH_CLIENT_SECRETS_FILE": "/full/path/to/client_secrets.json"
      }
    }
  }
}
```

Service Account:
```json
{
  "mcpServers": {
    "gscServer": {
      "command": "/full/path/to/mcp-gsc/.venv/bin/python",
      "args": ["/full/path/to/mcp-gsc/gsc_server.py"],
      "env": {
        "GSC_CREDENTIALS_PATH": "/full/path/to/service_account.json",
        "GSC_SKIP_OAUTH": "true"
      }
    }
  }
}
```

Mac path examples:
- Python: `/Users/yourname/Documents/mcp-gsc/.venv/bin/python`
- Script: `/Users/yourname/Documents/mcp-gsc/gsc_server.py`

---

### Step 3 — Test

Ask your AI assistant: **"List my GSC properties"**

If you see your properties — it's working. If not, ask: **"Call get_capabilities"** to see auth status and diagnose the issue.

---

## Environment Variables Reference

| Variable | Required | Default | Description |
|---|---|---|---|
| `GSC_OAUTH_CLIENT_SECRETS_FILE` | OAuth only | — | Absolute path to your OAuth client secrets JSON. Always required when using `uvx`. |
| `GSC_CREDENTIALS_PATH` | Service account only | — | Absolute path to your service account JSON key. Always required when using `uvx`. |
| `GSC_SKIP_OAUTH` | No | `false` | Set to `"true"` to force service account auth and skip OAuth entirely |
| `GSC_DATA_STATE` | No | `"all"` | `"all"` matches the GSC dashboard. `"final"` returns only confirmed data (2–3 day lag). |
| `GSC_ALLOW_DESTRUCTIVE` | No | `false` | Set to `"true"` to enable add/delete site and delete sitemap tools |
| `MCP_BEARER_TOKEN` | Hosted only | — | Required for any internet-exposed deployment. Enables `Authorization: Bearer …` enforcement on `/sse` and exposes an unauthenticated `/healthz`. See **Hosted Deployment (Fly.io)**. |

---

## Cursor Marketplace

One-click install available — search for `mcp-search-console` in the Cursor Marketplace.

After installing, configure your credentials (see Step 1 above) then use the bundled skills directly in Cursor Agent chat:

| Skill | How to invoke | What it does |
|---|---|---|
| `seo-weekly-report` | *"Run the SEO weekly report for example.com"* | Full 28-day performance summary with period-over-period comparison and top queries |
| `cannibalization-check` | *"Check for keyword cannibalization on example.com"* | Finds queries where multiple pages compete; recommends which to keep |
| `indexing-audit` | *"Audit indexing for my top pages"* | Batch-inspects top 20 pages and returns a prioritized fix list |
| `content-opportunities` | *"Find content opportunities for example.com"* | Surfaces position-11-20 queries with high impressions and low CTR |

---

## Sample Prompts

| Tool | Sample Prompt |
|------|--------------|
| `list_properties` | "List all my GSC properties and tell me which ones have the most pages indexed." |
| `get_search_analytics` | "Show me the top 20 search queries for mywebsite.com in the last 30 days, highlight any with CTR below 2%, and suggest title improvements." |
| `get_performance_overview` | "Create a visual performance overview of mywebsite.com for the last 28 days, identify any unusual drops or spikes, and explain possible causes." |
| `check_indexing_issues` | "Check these pages for indexing issues: mywebsite.com/product, mywebsite.com/services, mywebsite.com/about" |
| `inspect_url_enhanced` | "Do a comprehensive inspection of mywebsite.com/landing-page and give me actionable recommendations." |
| `compare_search_periods` | "Compare my site's performance between January and February. What queries improved the most?" |
| `get_advanced_search_analytics` | "Analyze queries with high impressions but positions below 10, filtered to mobile traffic in the US only." |

---

## Troubleshooting

### `spawn uvx ENOENT` or `command not found: uvx`

Your AI client can't find `uvx`. Use the full path instead of just `uvx`:

```bash
# Find your full path:
which uvx
# Typically: /Users/YOUR_NAME/.local/bin/uvx
```

Replace `"command": "uvx"` with `"command": "/Users/YOUR_NAME/.local/bin/uvx"` in your config.

### `uv --version` gives "command not found" right after installing

The installer updates `~/.local/bin` but your current Terminal session doesn't see it yet. Run:

```bash
source $HOME/.local/bin/env
```

Then add it permanently:
```bash
echo 'source $HOME/.local/bin/env' >> ~/.zshrc
```

### Authentication failed / credentials file not found

Make sure you are using the **absolute path** to your credentials file — not a relative path, not `~/`. Example:
```
/Users/yourname/Documents/client_secrets.json   ✅
~/Documents/client_secrets.json                 ✅
client_secrets.json                              ❌
```

### MCP only works in Claude Desktop app, not the website

The MCP server runs locally on your machine. It only works in the **Claude Desktop app** (downloaded from [claude.ai/download](https://claude.ai/download)), not in the claude.ai browser interface.

### AI Client Configuration Issues

1. Make sure all file paths in your config are correct absolute paths
2. Fully quit (`Cmd+Q`) and reopen the app after any config change — just closing the window is not enough
3. Ask your AI assistant to "call get_capabilities" — it will report the exact auth status and error

---

## Safety: Destructive Operations

By default, `add_site`, `delete_site`, and `delete_sitemap` are disabled. To enable them:

```json
"GSC_ALLOW_DESTRUCTIVE": "true"
```

---

## Remote Deployment & Docker (Advanced)

The standard setup runs the server locally. This section is only for users who want to run it on a remote server or in a container.

### HTTP Transport

```bash
MCP_TRANSPORT=streamable-http MCP_HOST=0.0.0.0 MCP_PORT=3001 python gsc_server.py
```

The MCP endpoint is mounted at `/mcp`. (Older SSE transport on `/sse` was removed when this repo moved to `mcp[cli]` 1.27.) Modern MCP clients use streamable HTTP; pin a pre-1.27 fork if you need SSE.

| Variable | Default | Description |
|---|---|---|
| `MCP_TRANSPORT` | `stdio` | Set to `streamable-http` for network/remote use. `http` is accepted as an alias. |
| `MCP_HOST` | `127.0.0.1` | Host to bind |
| `MCP_PORT` | `3001` | Port to bind |
| `MCP_BEARER_TOKEN` | — | If set, requires `Authorization: Bearer <token>` on every request and exposes `/healthz`. Recommended for any internet-exposed deployment. |

### Docker

```bash
docker build -t mcp-gsc .

docker run \
  -e MCP_TRANSPORT=streamable-http \
  -e MCP_HOST=0.0.0.0 \
  -e MCP_PORT=3001 \
  -e GSC_CREDENTIALS_PATH=/app/credentials.json \
  -v /path/to/credentials.json:/app/credentials.json \
  -p 3001:3001 \
  mcp-gsc
```

### Hosted Deployment (Fly.io)

Run the server as a persistent HTTPS endpoint protected by a bearer token, so any MCP client that supports remote SSE servers can call it without a local install. Single-tenant by design — one operator, one token.

> **Before you start:** the server speaks the modern **streamable HTTP** MCP transport (single `/mcp` endpoint). If your client only supports the older SSE transport, this build won't work — pin a pre-1.27 fork or upgrade your client.

The entrypoint supports two auth modes. **OAuth is the recommended path right now** because Google's Search Console UI has a known bug where adding a service-account email returns "Failed to add user: email address not found" — the SA grant silently fails. OAuth bypasses this by acting as your own Google identity. When the upstream bug is fixed, you can switch to the SA path with no other changes.

#### Option A — OAuth mode (recommended)

##### 1. Configure the OAuth consent screen and client (one-time)

1. Open [Google Cloud Console](https://console.cloud.google.com/), pick (or create) a project, then **APIs & Services → Library** → enable **Google Search Console API**.
2. **APIs & Services → OAuth consent screen**:
   - **User type: External** (required for personal Gmail accounts; "Internal" is Workspace-only).
   - Fill in app name (e.g. `mcp-gsc`), your support email, your developer email. Save.
   - **Scopes** step → **Add or Remove Scopes** → search and add `https://www.googleapis.com/auth/webmasters` → Update → Save.
   - **Test users** step → add your own Google account email (the one with GSC access). Save.
3. **APIs & Services → Credentials → + Create Credentials → OAuth client ID**:
   - **Application type: Desktop app**.
   - Name it (e.g. `mcp-gsc local`). **Create**.
   - Download the JSON. This is your `client_secrets.json`. Keep it safe; do not commit it.

##### 2. Mint `token.json` locally (one-time per refresh-token cycle)

```bash
# From the repo root, with client_secrets.json at the path you just downloaded:
GSC_OAUTH_CLIENT_SECRETS_FILE=/path/to/client_secrets.json \
  uv run python gsc_server.py
```

This launches stdio mode, opens a browser for Google login, and writes a fresh `token.json` to the user config directory:

- macOS: `~/Library/Application Support/mcp-gsc/token.json`
- Linux: `~/.config/mcp-gsc/token.json`

Confirm it works by running `list_properties` against the freshly minted token (kill the stdio server with Ctrl-C first):

```bash
GSC_OAUTH_CLIENT_SECRETS_FILE=/path/to/client_secrets.json \
  uv run python -c "import asyncio, gsc_server; print(asyncio.run(gsc_server.list_properties()))"
```

You should see your real GSC properties listed. If not, the OAuth grant did not include the right scope or the right Google account.

##### 3. Deploy to Fly

```bash
# Install flyctl: https://fly.io/docs/hands-on/install-flyctl/
fly auth login

# Edit fly.toml and change `app` to a globally unique name.
fly apps create <your-app-name>

fly secrets set MCP_BEARER_TOKEN="$(openssl rand -hex 32)"
fly secrets set GSC_OAUTH_CLIENT_SECRETS_JSON="$(cat /path/to/client_secrets.json)"
fly secrets set GSC_OAUTH_TOKEN_JSON="$(cat ~/Library/Application\ Support/mcp-gsc/token.json)"

fly deploy
```

The entrypoint materializes both files inside the container at startup; no Fly Volume needed.

##### Refresh-token expiry — the part you have to manage

Refresh tokens minted by an OAuth app in **Testing** state expire after **7 days**. When that happens you'll see auth failures from the hosted server. Fix:

```bash
# Re-mint locally (browser flow):
GSC_OAUTH_CLIENT_SECRETS_FILE=/path/to/client_secrets.json uv run python gsc_server.py
# Ctrl-C after browser flow completes, then push the new token to Fly:
fly secrets set GSC_OAUTH_TOKEN_JSON="$(cat ~/Library/Application\ Support/mcp-gsc/token.json)"
```

To get permanent refresh tokens you'd need to publish the OAuth consent screen to **Production**, which for the sensitive `webmasters` scope requires Google's verification process (typically days–weeks of paperwork). Worth doing only if you're committing to long-term hosted use.

#### Option B — Service-account mode (currently blocked by Google's UI bug)

Once Google fixes the "Failed to add user: email address not found" bug, this becomes the lower-maintenance path — service-account credentials don't expire.

1. **APIs & Services → Service Accounts → Create Service Account** in the same project. Skip the "Grant access" steps. Open the new SA → **Keys → Add Key → Create New Key → JSON**. Save the file.
2. Copy the SA email (`<name>@<project>.iam.gserviceaccount.com`).
3. In [Search Console](https://search.google.com/search-console), open each property → **Settings → Users and permissions → Add User** → paste the SA email → grant **Full** access. *(This is the step Google's UI is currently rejecting.)*
4. Deploy with the SA secret instead of the OAuth pair:
   ```bash
   fly secrets set GSC_SERVICE_ACCOUNT_JSON="$(cat /path/to/service_account.json)"
   # Optional: clear the OAuth secrets so the SA branch wins
   fly secrets unset GSC_OAUTH_CLIENT_SECRETS_JSON GSC_OAUTH_TOKEN_JSON
   fly deploy
   ```

#### Verify the deployment

```bash
APP=https://<your-app>.fly.dev
TOKEN=<your-bearer-token>

curl -i $APP/healthz                                          # 200 ok
curl -i -X POST $APP/mcp                                      # 401 unauthorized

curl -i -X POST -H "Authorization: Bearer $TOKEN" \
     -H 'Content-Type: application/json' \
     -H 'Accept: application/json, text/event-stream' \
     -d '{"jsonrpc":"2.0","method":"initialize","id":1,"params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"smoke","version":"0"}}}' \
     $APP/mcp                                                  # 200 + initialize response
```

#### Wire into a client

> **Note:** the exact JSON shape for remote MCP servers has changed between releases. Check your client's current docs before pasting verbatim.

```json
{
  "mcpServers": {
    "gsc": {
      "url": "https://<your-app>.fly.dev/mcp",
      "headers": { "Authorization": "Bearer <your-token>" }
    }
  }
}
```

In your AI client, ask: *"Call get_capabilities"* (returns the tool list) then *"List my GSC properties"* (returns the properties the configured account has access to).

#### Caveats

- **OAuth refresh tokens expire after 7 days in Testing mode.** See "Refresh-token expiry" above. Plan to either re-mint weekly or invest in app verification — better still, switch the consent screen to **Internal** if your project is in a Google Workspace org (no expiry, no warnings).
- **Scale-to-zero is partial.** `auto_stop_machines = "stop"` only stops the VM when no connections are open. Streamable HTTP can hold long-lived response streams, so if your MCP client keeps a session warm in the background, the machine stays warm and you pay full-time. Cost truly drops to ~$0 only between client sessions.
- **Single shared bearer token.** No per-user identity, no granular revocation. Rotating means `fly secrets set MCP_BEARER_TOKEN=...` (rolling restart, drops sessions) and updating every client.
- **Keep `GSC_ALLOW_DESTRUCTIVE` unset.** A leaked token plus destructive tools = an attacker can delete sites and sitemaps from your Search Console.
- **DNS rebinding protection** is auto-enabled when the server binds localhost (so local dev is safe by default). When `MCP_HOST=0.0.0.0` (production) it stays off, and the bearer-auth middleware is the actual gate.

---

## Related Tools

**[Advanced GSC Visualizer](https://www.advancedgsc.com/?utm_source=github&utm_medium=readme&utm_campaign=mcp-gsc&utm_content=related-tools)** — A Chrome extension (14,000+ users) with interactive charts, one-click export of up to 25,000 rows, keyword cannibalization detection, and an AI assistant — all directly inside Google Search Console. Built by the same author. [Install from the Chrome Web Store →](https://chromewebstore.google.com/detail/advanced-gsc-visualizer/cdiccpnglfpnclonhpchpaaoigfpieel)

---

## Contributing

Found a bug or have an idea for improvement? Open an issue or submit a pull request on GitHub.

---

## License

MIT License. See the [LICENSE](LICENSE) file for details.

---

## Changelog

### [0.3.2] — April 2026
- **OAuth browser flow fixed for uvx** — removed `isatty` block that prevented the OAuth browser window from opening when running as an MCP subprocess on macOS. OAuth + `uvx` now works out of the box.
- **`get_capabilities` tool** — returns all available tools grouped by category plus live auth status in one call.
- **Better auth error messages** — all tools now explicitly tell you to call `reauthenticate` when credentials are missing or expired.
- **Improved `list_properties` description** — better semantic tool discovery in clients that use lazy tool loading.

### [0.3.1] — April 2026
- Fixed `list_properties` masking real auth errors; fail-fast on missing credentials.

### [0.3.0] — April 2026
- Cursor Marketplace plugin with 4 bundled SEO skills
- Stable token storage in platform user config dir (survives `uvx` upgrades)
- Structured JSON output for all data tools
- 39 unit tests

### [0.2.2] — April 2026
- Safety mode for destructive tools (disabled by default)
- HTTP/SSE transport for remote deployments
- Dockerfile

### [0.2.1] — March 2026
- `reauthenticate` tool for switching Google accounts
- Fixed sitemap TypeError crash
- Fixed domain property 404 errors

### [0.2.0] — March 2026
- `dataState: "all"` by default (matches GSC dashboard)
- Flexible `row_limit` parameter (up to 500)
- Multi-dimension filtering for advanced analytics

### [0.1.0] — Initial release
- 19 tools covering property management, search analytics, URL inspection, and sitemap management
- OAuth and service account authentication
