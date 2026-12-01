<img src="https://cdn.jsdelivr.net/gh/caiogondim/dotfiles/logo/logo.svg">

# dotfiles

My dotfiles

## Usage / Scripts

This project uses the native Node.js task runner to execute scripts. To run a script, use `node --run <script>`.

- `node --run sync`: Synchronizes and installs all agent skills. Executes `scripts/sync` to copy skills from this repository (`skills/`) to your local agent directories (`~/.claude/skills`, `~/.pi/agent/skills`, and `~/.gemini/antigravity/skills`).

## Claude

The global Claude Code instructions live in `claude/CLAUDE.md`. Link the file to its place in `~/.claude`:

```sh
ln -s "$PWD/claude/CLAUDE.md" ~/.claude/CLAUDE.md
```

## Credits

That project is highly inspired in those ones:

- [Mathias Bynen's dotfiles](https://github.com/mathiasbynens/dotfiles)
- Icon by Mat Stevens, from the Noun Project