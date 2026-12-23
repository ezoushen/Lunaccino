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
- It turns on when you plug in and off when you switch to battery. You can still
  switch it by hand; that lasts until you next plug in or unplug.
- With "Open at login" ticked, it starts again after you log in following a restart.
- After a crash, sleep stays disabled. Reopen and quit it, or use the manual reset.
- If you drag the icon off the menu bar, macOS hides it. Bring it back in
  System Settings > Menu Bar.
- If you switch it on while on battery, the Mac won't sleep. Don't put it in a bag.

Manual reset: `sudo pmset -a disablesleep 0`

Remove: untick "Open at login", quit Lunaccino, `sudo rm /etc/sudoers.d/lunaccino`,
delete `/Applications/Lunaccino.app` and this folder.
