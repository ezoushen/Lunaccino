# StayUp

A menu bar switch that keeps this Mac awake, display included, with the lid closed.

    ./build.sh                                  # test and build
    ditto build/StayUp.app /Applications/StayUp.app
    open /Applications/StayUp.app

The first time you switch it on, macOS asks for your password so it can add
`/etc/sudoers.d/stayup`, which allows only the on and off commands. The password
goes to macOS, never to StayUp, and is not stored.

- Cup icon: on. Moon icon: off. The icon follows the real system setting.
- Turning it off or quitting restores normal sleep.
- After a crash, the next launch restores normal sleep.
- It is off after a restart until you turn it on, even with "Open at login".
- While it is on, the Mac won't sleep even on battery. Don't put it in a bag.

Manual reset: `sudo pmset -a disablesleep 0`

Remove: untick "Open at login", quit StayUp, `sudo rm /etc/sudoers.d/stayup`,
delete `/Applications/StayUp.app` and this folder.
