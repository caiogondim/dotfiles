#!/bin/bash

# Print one animal emoji, stable per shell session.
# STARSHIP_SESSION_KEY (exported by `starship init`) is generated once per
# session, so the same key -> same animal until a new terminal opens.

animals=(🐉 🦄 🐲 🦖 🦕 🐙 🦑 🦞 🦀 🐊 🐢 🦎 🐍 🦅 🦉 🦆 🦚 🦜 🦩 🐝 \
         🦋 🐛 🐌 🐞 🦂 🦁 🐯 🐆 🐴 🦓 🦌 🐘 🦏 🦛 🐪 🦒 🦬 🦙 🐺 🦊 \
         🦝 🐻 🐨 🐼 🦥 🦦 🦡 🐧 🐦 🐰 🦔 🐳 🐬 🦈 🐠 🐡 🦭 🦫 🦘)

key="${STARSHIP_SESSION_KEY:-0}"
key="${key//[!0-9]/}"          # keep digits only
key="${key:-0}"
idx=$(( 10#$key % ${#animals[@]} ))   # 10# forces base-10 (avoids octal on leading zeros)
printf '%s' "${animals[idx]}"
