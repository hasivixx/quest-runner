# Quest Runner

Complete Discord **play** quests on Linux without installing the game.

Discord detects games by looking for running processes with known executable
names. Quest Runner starts a tiny idle process (≈5 KB, uses no CPU) with the
right name, so Discord shows "Playing …" and counts the quest time.

Works with the **native** Discord client and the **Flatpak** one
(`com.discordapp.Discord`), including Canary, PTB, and Phoenix.

## Install

```sh
git clone https://github.com/hasivixx/quest-runner
cd quest-runner
./install.sh
```

This installs for your user only (`~/.local/bin`, no root). You need `gcc` and
`python3`. The GUI also needs GTK4 + libadwaita for Python:

| Distro | Command |
|---|---|
| Fedora | `sudo dnf install python3-gobject gtk4 libadwaita` |
| Debian / Ubuntu | `sudo apt install python3-gi gir1.2-gtk-4.0 gir1.2-adw-1` |
| Arch | `sudo pacman -S python-gobject gtk4 libadwaita` |

Only x86_64 is supported for now.

To uninstall: `./install.sh --uninstall`

## Use

Open Discord first, then either:

**GUI**: open **Quest Runner** from your app launcher (or run `quest-gui`),
search for the game, press ▶. Auto-stop defaults to 16 minutes (quests need 15)
and only works while the window is open.

**CLI**:

```sh
quest search fortnite          # find a game and its app id
quest run <app_id> -m 16       # play for 16 minutes, then stop
quest run terraria             # play until you stop it
quest status                   # what's running
quest stop                     # stop everything
quest clean                    # stop everything and delete the fake game files
```

If a game isn't detected, try another executable name: pick it in the GUI
dropdown, or use `quest run <app_id> -e 2` (numbers follow the order shown by
`quest search`).

### Video quests

Quest Runner doesn't fake video quests. Those are tracked by Discord's servers
from the video player, not by anything on your PC. Watch them in Discord (muted
in the background is fine). The ★ button or `quest open` opens the Quests page.

## How it works

1. The list of detectable games comes from
   `https://discord.com/api/applications/detectable` (cached for a day in
   `~/.cache/quest-runner`).
2. The dummy binary is copied to `games/<app_id>/<executable name>` and started.
3. Discord scans running processes, sees the name, and marks the game as playing.

**Flatpak Discord** runs in its own PID namespace and can't see processes
outside its sandbox. Quest Runner starts the dummy inside the sandbox with
`flatpak enter`, and keeps the files in `~/.var/app/<app>/data/quest-runner/`
where the sandbox can read them. For native Discord the files go in
`~/.local/share/quest-runner/games/`.

The dummy (`src/dummy.c`) is a static binary without libc, so it runs the same
way on the host and inside any Flatpak runtime.

Quest Runner never reads your Discord token and never talks to Discord's API
except to download the public game list.

## Not supported

- **Discord in a browser, Vesktop, Legcord** and other third-party clients:
  quests need the official desktop client.
- **Snap Discord**: untested.

## Disclaimer

This is for personal and educational use. Faking game activity may go against
Discord's Terms of Service. Use it at your own risk: the authors aren't
responsible for account actions or anything else that results.

Not affiliated with or endorsed by Discord Inc.

## Credits

[quest-runner (original repo)](https://github.com/xenutheflock/quest-runner)

Inspired by
[markterence/discord-quest-completer](https://github.com/markterence/discord-quest-completer)
(Windows, MIT). Quest Runner is a separate Linux implementation.

## License

[MIT](LICENSE)
