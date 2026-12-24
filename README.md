<p align="center">
  <img src="icon.svg" width="160" alt="Lunaccino icon: a coffee cup seen from above with a crescent moon in the foam">
</p>

<h1 align="center">Lunaccino</h1>

<p align="center">
  A tiny macOS menu bar switch that keeps your Mac awake with the lid closed.
</p>

Lunaccino keeps a closed MacBook, display included, awake while it is plugged in, so
you can still reach it over Screen Sharing or leave long jobs running. On battery it
steps aside and your Mac sleeps as usual.

## Features

- **Follows the charger.** Turns on when you plug in and off when you switch to battery.
- **Manual switch.** Turn it on or off from the menu. Your choice lasts until you next
  plug in or unplug, or until the app reopens.
- **Honest icon.** A cup means on and a moon means off, read from the real system setting.
- **Opens at login**, if you tick it in the menu.
- **Small.** Two Swift files, no dependencies and no network access.

## Install

There is no download yet, so you build it yourself. You need macOS 13 or later and
Apple's command line tools (`xcode-select --install`). So far it has only been tested
on macOS 27 with Apple silicon.

```sh
git clone https://github.com/ezoushen/Lunaccino.git
cd Lunaccino
./build.sh
ditto build/Lunaccino.app /Applications/Lunaccino.app
open /Applications/Lunaccino.app
```

Then click the menu bar icon and choose **Keep awake with lid closed**. The first time,
macOS asks for your password. After that, Lunaccino can switch itself.

## Permission

Changing this sleep setting needs administrator rights. [`setup.sh`](setup.sh) adds one
rule, `/etc/sudoers.d/lunaccino`, that allows only these two commands without a password:

```sh
pmset -a disablesleep 1   # on
pmset -a disablesleep 0   # off
```

macOS handles your password. Lunaccino never sees or stores it.

## Good to know

- **Heat:** if you switch it on while on battery, your Mac won't sleep. Don't put it in a bag.
- **Restarts:** it can only start after you log in.
- **Lock screen:** pressing Escape there turns the display off, even while Lunaccino is on.

## Troubleshooting

**The icon is missing.** Dragging it off the menu bar makes macOS hide it. Turn Lunaccino
back on in **System Settings > Menu Bar**.

**The Mac won't sleep after a crash.** Open Lunaccino and quit it, or run
`sudo pmset -a disablesleep 0`.

## Uninstall

1. Untick **Open at login** in the menu, then quit Lunaccino.
2. Delete `/Applications/Lunaccino.app`.
3. Run `sudo rm /etc/sudoers.d/lunaccino`.

## Development

`./build.sh` runs the tests, then builds and signs the app for your own Mac. The tests use
a fake `pmset`, so they never change your sleep setting.

| File | What it does |
| --- | --- |
| `Power.swift` | On, off and charger logic |
| `main.swift` | Menu bar app |
| `setup.sh` | Adds the permission rule |
| `tests/main.swift` | Tests |
| `icon.svg`, `Lunaccino.icns` | Icon source and the built icon |
