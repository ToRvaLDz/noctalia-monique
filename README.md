# Monique — Noctalia Plugin

[![GitHub Stars](https://img.shields.io/github/stars/ToRvaLDz/noctalia-monique?style=flat-square&color=yellow)](https://github.com/ToRvaLDz/noctalia-monique/stargazers)
[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-support-orange?style=flat-square&logo=buy-me-a-coffee)](https://buymeacoffee.com/marcomigozzi)

Switch monitor profiles from the Noctalia bar. Shows the active profile as a tooltip and lets you switch between saved [Monique](https://github.com/ToRvaLDz/monique) configurations.

## Features

- Displays the active monitor profile in the bar (optional)
- Switch profiles from the panel with a single click
- Tooltip on hover with the active profile name
- Configurable refresh interval (v5: icon and text colors come from the standard widget settings)

## Requirements

- [Monique](https://github.com/ToRvaLDz/monique) installed and available in `$PATH`
- Noctalia v5 (plugin API 60, Noctalia ≥ 5.7.0) or Noctalia v4 (≥ 4.0.0)

The `monique/` folder ships both versions side by side: Noctalia v5 reads `plugin.toml` and the `.luau` entries, Noctalia v4 reads `manifest.json` and the QML files.

## Installation (Noctalia v5)

Monique is listed in the [Noctalia plugin store](https://noctalia.dev/plugins/community/monique). Install it from **Settings → Plugins**, or from the shell:

```bash
noctalia msg plugins enable torvaldz/monique
```

To track this repository directly instead, add it as a plugin source first:

```bash
noctalia msg plugins source add monique git https://github.com/ToRvaLDz/noctalia-monique
noctalia msg plugins enable torvaldz/monique
```

Then add the `torvaldz/monique:widget` widget to a bar from the Noctalia settings.

- **Left click** opens the profile panel
- **Right click** opens the Monique GUI
- **Middle click** opens the widget settings

Switch a profile from the shell:

```bash
noctalia msg plugin torvaldz/monique:service all switch "Profile name"
noctalia msg panel-toggle torvaldz/monique:panel
```

## Installation (Noctalia v4)

Copy or symlink the `monique/` folder into your Noctalia plugins directory:

```bash
ln -s ~/path/to/noctalia-monique/monique ~/.config/noctalia/plugins/monique
```

Then add the widget to your bar from the Noctalia settings.
