# Lunaccino

A menu bar switch that keeps this Mac awake, display included, with the lid closed.

    ./build.sh                                  # test and build
    ditto build/Lunaccino.app /Applications/Lunaccino.app
    open /Applications/Lunaccino.app

The first time you switch it on, macOS asks for your password so it can add
`/etc/sudoers.d/lunaccino`, which allows only the on and off commands. The password
goes to macOS, never to Lunaccino, and is not stored.

- Cup icon: on. Moon icon: off. The icon follows the real system setting.
- Turning it off or quitting restores normal sleep.
- After a crash, the next launch restores normal sleep.
- It is off after a restart until you turn it on, even with "Open at login".
- While it is on, the Mac won't sleep even on battery. Don't put it in a bag.

Manual reset: `sudo pmset -a disablesleep 0`

Remove: untick "Open at login", quit Lunaccino, `sudo rm /etc/sudoers.d/lunaccino`,
delete `/Applications/Lunaccino.app` and this folder.
