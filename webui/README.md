# Claude Code Haha - Web UI

Standalone browser-based UI for [Claude Code Haha](https://github.com/NanmiCoder/cc-haha).

## Usage

### Prerequisites

- A running Claude Code Haha server (`SERVER_PORT=33055 bun run src/server/index.ts`)
- Bun installed (for development)

### Development

```bash
bun install
bun run dev        # Vite dev server at http://localhost:33056
```

### Production Build

```bash
bun run build      # Output in webui/dist/
```

### Connect to Server

The Web UI automatically connects to `http://127.0.0.1:33055` (the default server port).

For remote connections, pass `?serverUrl=<url>&h5Token=<token>` in the URL, or use the H5 connection screen.

## What's Different from Desktop

This is a pure web UI — no Electron, no Tauri, no native APIs:

- **Terminal**: Not available in browser
- **File dialogs**: Uses browser `<input type="file">` / `showDirectoryPicker`
- **Desktop updates**: Not applicable
- **Preview webview**: Not applicable
- **Everything else**: Works as-is (chat, sessions, settings, MCP, workspace)

## Project Structure

```
webui/
  src/            # React app source
  public/         # Static assets
  dist/           # Build output (gitignored)
  package.json    # Dependencies (no Electron deps)
  vite.config.ts  # Pure web Vite config
```
