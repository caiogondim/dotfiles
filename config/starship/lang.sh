#!/bin/bash

# Language detection with priority (first match wins)
# Outputs: icon version  (plain text, styled by starship format)
# Priority: Rust > Golang > PHP > Swift > Node

# Rust
if [ -f "Cargo.toml" ]; then
    version=$(rustc --version 2>/dev/null | cut -d' ' -f2)
    [ -n "$version" ] && echo " $version" && exit 0
fi

# Golang
if [ -f "go.mod" ]; then
    version=$(go version 2>/dev/null | cut -d' ' -f3 | cut -c3-)
    [ -n "$version" ] && echo " $version" && exit 0
fi

# PHP
if [ -f "composer.json" ]; then
    version=$(php --version 2>/dev/null | head -n1 | cut -d' ' -f2)
    [ -n "$version" ] && echo " $version" && exit 0
fi

# Swift
if [ -f "Package.swift" ]; then
    version=$(swift --version 2>/dev/null | head -n1 | cut -d' ' -f4)
    [ -n "$version" ] && echo " $version" && exit 0
fi

# Node.js
if [ -f "package.json" ] || [ -f ".nvmrc" ] || [ -f ".node-version" ] || [ -d "node_modules" ]; then
    version=$(node --version 2>/dev/null)
    [ -n "$version" ] && echo " $version" && exit 0
fi
