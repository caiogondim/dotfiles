<img src="https://rawgit.com/caiogondim/dotfiles/master/logo/logo.svg">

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

## Starship

The [starship](https://starship.rs) prompt theme lives in `config/starship.toml`, with its helper scripts in `config/starship/`. Link both to their place in `~/.config`:

```sh
ln -s "$PWD/config/starship.toml" ~/.config/starship.toml
ln -s "$PWD/config/starship" ~/.config/starship
```

Then load it in `~/.zshrc`. Source `one-line.zsh` after `starship init`, since it wraps the prompt that init sets:

```sh
eval "$(starship init zsh)"
source ~/.config/starship/one-line.zsh
```

`one-line.zsh` keeps the pill line on one terminal line: when it is too wide, right halves of two-tone pills are hidden first, from the right, then whole pills are dropped from the right. Run its tests with `node --run test`.

## Credits

That project is highly inspired in those ones:

- [Mathias Bynen's dotfiles](https://github.com/mathiasbynens/dotfiles)
- Icon by Mat Stevens, from the Noun Project