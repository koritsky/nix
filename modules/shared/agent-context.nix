{ ... }:

# One global prompt for every agent: files/agents.md becomes Claude Code's
# ~/.claude/CLAUDE.md, Codex's ~/.codex/AGENTS.md and Antigravity's
# ~/.gemini/GEMINI.md (Antigravity is a plain package here, so a direct link).
let
  context = ../../files/agents.md;
in
{
  programs.claude-code.context = context;
  programs.codex.context = context;
  home.file.".gemini/GEMINI.md".source = context;
}
