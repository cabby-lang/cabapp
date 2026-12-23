# CabApp

The software centre for [Cabpatch](https://github.com/cabby-lang/cabpatch), written in [Cabby](https://github.com/cabby-lang/cabby), in the same look as cabbar, CabRider and the rest of the suite. Apps are found, installed and kept up to date, wherever they come from. By Thomas Paul Whalan.

```sh
cabapp              # the home page
cabapp gimp         # looking for gimp
cabapp --installed  # what's installed, and what's new
```

## Using it

**Discover** is the home page. Its first row is the Cabby suite, the programs made for this desktop in one look ("See all" lists them). Under that are the groups (Music and sound, Video, Graphics and photos, Office, Games, Internet, Learning and science, Development, Utilities), each a card with how many apps are in it, and then the well-known apps. Typing anywhere looks for apps: by name, or by what they do.

Each app is a card with its icon, what it does, where it comes from, and a button: **Install**, **Open** if it's installed, or **Update** if there's a newer one. Its own page says more, with its screenshots (from the system's AppStream lists, or Flatpak's own, fetched as it opens and kept in `~/.cache/cabapp/screenshots`), and under **Install it from** it lists everywhere it can come from: the system's packages, a Flatpak, or the suite. Each one is the same program; they differ in how new it is and how it updates. An installed one can be removed there.

**Installed** lists what's new first, each app with its own Update button, and **Update all** updates everything together. The system's own packages (libraries, security updates) are counted in one line rather than listed one by one. Under that is every installed app, with Open and Remove. Only apps are listed; the system's other packages stay out of the way. **Check now** (or Ctrl+R) asks the system for its newest lists. On Debian that asks for your password, because it's `apt-get update`.

**From**, down the side, shows the apps from one place only: everywhere, the system's packages (named for the system: Debian, Arch), Flatpak, or the Cabby suite.

Installing anything that changes the system asks for your password in a card, as Cabsettings does. The password goes to `sudo` on its input, never on a command line, and is kept for five minutes so a few installs in a row don't ask again. A Flatpak installs for you alone, so it doesn't ask at all. One job runs at a time and the rest wait their turn; the side card shows what's being done and what's next.

Keys: type to search · Enter opens the first app found · Escape goes back · Page Up and Page Down · Ctrl+R checks for updates.

## Where the apps come from

- **The system's packages:** AppStream's list (through `appstreamcli`), the same one GNOME Software and KDE's Discover show. On Debian that's the `appstream` package; on Arch, `appstream` and `archlinux-appstream-data`. Installing uses apt or pacman. Arch updates everything together (`pacman -Syu`), because updating one package alone can break the rest.
- **Flatpak**, if it's installed: its remotes' apps (Flathub's), installed for you (`flatpak install --user`).

When a place lists nothing, the home page (and its place under **From**) says why, with a button that puts it right: **Install AppStream** (and apt's lists fetched again, which brings Debian's app lists), **Install Flatpak**, or **Add Flathub** (for you alone).
- **The Cabby suite:** Cabweb, CabMail, CabRead, CabLife, CabRider, Cabemu, Cabview, Cabsettings, cabbar, Cabgreet, Cabpatch, cabmux and Kiln. Each is built from its source on GitHub (`~/.cache/cabapp/src`) with Cabby, then installed with `make install`. CabApp remembers the commit each was built from, so it can tell when GitHub has a newer one, and updating builds that.

On a Mac, Homebrew installs, updates and removes. There's no AppStream there, so for now only the suite is listed.

## Building it

```sh
make                # cabapp
make test           # its tests (tests/run.sh)
sudo make install   # with a .desktop file and an icon (sudo make uninstall takes them out again)
```

It needs Cabby 1.113.0 or newer.

## Tests

`tests/run.sh` runs the window by a script, with no screen, on a catalogue of its own (`tests/appstream.txt`, `flatpak.txt`, `installed.txt`, `updates.txt`) and with nothing installed for real: `$CABAPP_DRY` makes it say what it would run instead. It looks an app up and opens it (its screenshot shown), then installs it from the system's packages (a wrong password first, then the right one) and from Flatpak. After that it updates everything, removes an app, and builds one of the suite. Each command it would have run is checked. Then, with nothing listed, it checks it says why, and what Install AppStream and Add Flathub would run.

## Still to come

- Screenshots on an app's page, and its size and newest version for the system's packages.
- Snap and AppImage, as more places an app can come from.
- What an install is doing as it goes (its progress), not just that it's going.
- Homebrew's own list on a Mac.
