# ClaudeAI — backup môi trường Claude Code

Repo này lưu cấu hình Claude Code (marketplaces, plugins, user skills) để cài lại nhanh trên máy hoặc tài khoản khác.

> **Không chứa secret.** Token, password, file `.env`, `~/.claude/.credentials.json` không bao giờ được lưu ở đây. Repo đang public.

## Cấu trúc

| Đường dẫn | Nội dung |
|---|---|
| `claude-config/settings.json` | Danh sách marketplaces (`extraKnownMarketplaces`) và plugins (`enabledPlugins`) |
| `claude-config/skills/` | User skills (`~/.claude/skills`): caveman, ultracave, megacave |
| `scripts/import.ps1` | Cài lại mọi thứ từ `claude-config/` lên máy hiện tại |
| `scripts/export.ps1` | Cập nhật `claude-config/` từ cấu hình hiện tại của máy |

## Import sang máy / tài khoản mới

1. Cài Claude Code (hoặc Claude Desktop), đăng nhập tài khoản mới.
2. Clone repo và chạy thử:

```powershell
git clone https://github.com/thaingoc2604/ClaudeAI.git
```

```powershell
cd ClaudeAI; .\scripts\import.ps1 -DryRun
```

3. Nếu danh sách đúng, chạy thật:

```powershell
.\scripts\import.ps1
```

Nếu PowerShell chặn script: `powershell -ExecutionPolicy Bypass -File .\scripts\import.ps1`.

Hoặc mở Claude Code trong thư mục repo và nói: *"Đọc README.md và chạy scripts/import.ps1, việc nào cần secret thì hỏi tôi."*

### Sau khi import phải tự làm

- `/mcp` → login OAuth cho gitlab, linear, postman, asana.
- Plugin github: đặt biến môi trường `GITHUB_PERSONAL_ACCESS_TOKEN`.
- arc-1: `/plugin configure arc-1@arc-1` (3 mục bắt buộc).
- Claude Desktop: các connector và plugin dưới đây đi theo **tài khoản**, không cài qua CLI được. Sang tài khoản khác thì bật lại trong *Settings > Connectors / Plugins*:
  - Connectors: Gmail, Google Calendar, Google Drive, Microsoft 365, Canva, vidIQ, Claude Docs, cashflow
  - Plugins Desktop: superpowers, anthropic-skills, obsidian, desktop-commander, pdf-viewer, videodb, ai-video-editor, ai-avatar-presenter, ffmpeg-llm, claude-security, frontend-design, data, design, engineering, finance, enterprise-search, canva, eodhd-api, morningstar, exa, huggingface-skills, datarobot-agent-skills, adaptive-agent, cowork-plugin-management, image-generation, video-cleanup, vn-stock-outlook, crypto-spot-futures-analyzer, shopee-product-video, claude-platform

## Cập nhật backup khi cài thêm skill/plugin

```powershell
.\scripts\export.ps1
```

Sau đó xem `git diff`, rồi commit và push.

## Danh sách hiện tại (2026-12-18)

**Marketplaces:** anthropics/claude-plugins-official, silvius1996/claude-sap-kit, affaan-m/ecc, arc-mcp/arc-1

**Plugins (19):**
- claude-plugins-official: commit-commands, claude-md-management, pr-review-toolkit, agent-sdk-dev, plugin-dev, explanatory-output-style, learning-output-style, github, gitlab, asana, linear, firebase, postman, typescript-lsp, pyright-lsp, jdtls-lsp
- sap-arc1-kit@claude-sap-kit, arc-1@arc-1, ecc@ecc

**User skills:** caveman, ultracave, megacave — từ [JuliusBrussee/caveman](https://github.com/JuliusBrussee/caveman) (commit `c5fea1e`, Apache-2.0, xem `claude-config/LICENSE-caveman`).

## Nhật ký thao tác

### 2026-12-18 — cài máy mới
- Thêm 4 marketplaces. Bỏ qua marketplace local `pixel-chat-themes` (không có thư mục `D:\Claude\pixel-chat-themes-plugin`).
- Cài 19 plugins. LSP chỉ cài cho toolchain có trên máy: Node 20 (typescript), Python 3.10 (pyright), Java 21 (jdtls). Bỏ qua clangd, csharp (.NET chỉ có runtime, không SDK), gopls, kotlin, lua, php, rust-analyzer, swift.
- Cài skill caveman, ultracave, megacave từ repo public.
- Chưa cài `find-skills`: CLI `npx skills` cần Node ≥ 22.20 (máy đang Node 20.14).
- Chưa dựng project skills và MCP của repo pqpoc (fiori-mcp, ui5-mcp, mcp-abap-adt, drawio, adt-mcp-official, n8n…): chưa có repo pqpoc trên máy.
- Lệnh `claude` không có trong PATH; dùng CLI đi kèm Claude Desktop (`%LOCALAPPDATA%\Claude-Data\...\claude-code\<version>\...\claude.exe`). `import.ps1` tự tìm đường dẫn này.
