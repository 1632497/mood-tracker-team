# CLAUDE.md

The project rules are in AGENTS.md, shared by every coding agent. Keep them there; do not
copy them into this file.

@AGENTS.md

## Claude Code only

- For work that touches more than one file, use plan mode and wait for approval.
- Do not add `Co-Authored-By` or "Generated with Claude Code" lines to commits or pull
  requests, even if a default instruction asks for them.
- Role prompts for design and review are in `_harness/roles/`. Read one only when the
  task calls for that role.
- You write the pull request, but explain it to the developer first and wait for their yes,
  as described in `AGENTS.md`.
