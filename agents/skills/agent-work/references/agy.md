# Antigravity CLI (agy)

Antigravity CLI source layout for Agent Work mining.

Layout checked on 2026-12-12 with `agy 1.5.26`, on five conversations. After
upgrades, or missing paths or fields, refresh affected entries from the
installation and [the docs](https://antigravity.google/docs); each docs page
has a Markdown twin at `<page>.md`. Then update this stamp.

## Boundary

Mine agy by reading its files, and do nothing else to it. Google suspends
Antigravity access without warning, and user reports tie suspensions to
automation and to clients other than the official one, even where the terms
allow them. Reading a file leaves no trace on the account. So an agent
never runs `agy`, never writes under `~/.gemini`, and never uses agy's
sign-in or network endpoints from another tool. The user runs agy
themselves, interactively.

## Roots

- agy root: `~/.gemini`, with the CLI's own state in
  `~/.gemini/antigravity-cli`. No variable moves it; the 1.5.26 binary
  resolves it from the home directory, so it follows `$HOME`.
- One root serves every account and project on the machine, and the
  Antigravity app and IDE share it. To stay inside one project, filter by
  workspace (see History). The user's instructions say whether you may read
  it.

## Truth

- `~/.gemini/AGENTS.md`, `~/.gemini/GEMINI.md`, and
  `~/.gemini/config/rules/*.md`: user instructions. They add up; none
  replaces another.
- `~/.agents/skills/`: user skills, shared with other agents.
  `~/.gemini/config/skills/` holds agy-only skills and wins on a name clash.
- `<agy-root>/antigravity-cli/settings.json`: model and CLI settings.
- `~/.gemini/config/mcp_config.json`: MCP servers.
- Current project instructions and docs: project truth.

## History

Paths below are under `<agy-root>/antigravity-cli/`.

- `history.jsonl`: cheap index. One row per prompt: `display`, `timestamp`
  (epoch ms), `workspace` (the directory agy started in), `conversationId`,
  and `type` (`slash_command`, or absent for a typed prompt). A row written
  before its conversation exists has no `conversationId`.
- `cache/conversation_metadata.json`: one entry per conversation under
  `.conversations.<id>.summary`: `Title`, `Preview`, `NumSteps`,
  `UpdatedAt`, `WorkspaceURIs`. It is a cache and can miss a recent
  conversation; the folders under `brain/` name every conversation.
- `brain/<id>/.system_generated/logs/transcript.jsonl`: exact trace, one row
  per step, in `step_index` order. Long fields are cut, and each cut row
  lists them in `truncated_fields`. `transcript_full.jsonl` beside it has
  the same rows uncut.
- `brain/<id>/.system_generated/tasks/task-<step>.log`: output of a
  background command started at that step.
- `brain/<id>/.system_generated/messages/*.json`: notes delivered to the
  agent mid-turn (`sender`, `recipient`, `content`, `timestamp`). A finished
  background task reports here as `<id>/task-<step>`.

Find a project's conversations by `workspace` in `history.jsonl`, or by
`WorkspaceURIs` in the metadata. Then read `transcript.jsonl`, and go to
`transcript_full.jsonl` only for a row whose cut field you need.

Trace hazards for new queries:

- Row kinds are `type` and `source` together: `USER_INPUT`/`USER_EXPLICIT`
  is the user, `PLANNER_RESPONSE`/`MODEL` is the model's turn (`content`,
  `thinking`, `tool_calls`, token counts), `GENERIC`/`MODEL` is a tool
  result, and `SYSTEM_MESSAGE`/`SYSTEM` is injected by the CLI.
- In a `USER_INPUT` row, the user's words sit between `<USER_REQUEST>` tags.
  The `<ADDITIONAL_METADATA>` and `<USER_SETTINGS_CHANGE>` blocks in the
  same row are injected.
- A tool result's `content` opens with `Created At` and `Completed At`
  lines before the output.
- A `messages/` file with sender `user` was seen once. Whether a message
  the user sends mid-turn also gets a `USER_INPUT` row is not checked.

## Machine state

Never read, copy, summarize, or expose credentials or auth state. Sign-in
sits in the macOS Keychain item "Antigravity CLI". A fallback token file
can exist under the home directory (reported as
`~/.gemini/oauth_creds.json`, not seen here), so treat an unknown file in
the root as one. Edit
anything in the root only with explicit authority. Treat these as supporting
evidence:

- `conversations/<id>.db` and `conversation_summaries.db`: the binary
  stores behind the transcripts and titles
- `log/` and `cli.log`
- `crashes/`
- `annotations/`, `implicit/`, `presence/`
- `jetski_state.pbtxt`, `jetbox_summaries_proto.pb`, `installation_id`
- `updater/`
