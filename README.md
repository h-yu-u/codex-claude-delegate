# Codex-Claude Delegate Installer

一键安装：

```bash
chmod +x install.sh
./install.sh
```

脚本会注入四个文件：

```text
AGENTS.md                    -> ~/.codex/AGENTS.md
claude-delegate.config.toml  -> ~/.codex/claude-delegate.config.toml
codex-claude-exec            -> ~/.local/bin/codex-claude-exec
SKILL.md                     -> ~/.agents/skills/codex-claude-delegate/SKILL.md
```

如果目标文件已经存在，默认会先生成 `.bak.YYYYmmdd-HHMMSS` 备份再覆盖。常用选项：

```bash
./install.sh --dry-run
./install.sh --force
./install.sh --home /path/to/home
```

安装后确保 `~/.local/bin` 在 `PATH` 中，然后验证：

```bash
codex-claude-exec --help
```
