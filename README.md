# Install

## 1. archinstall
- Profile: **Minimal**
- Create a normal user and answer **yes** to sudo/superuser
- Network: "Copy ISO configuration" (impala) or NetworkManager (nmtui) both work

## 2. After the first boot, log in as your user
    sudo pacman -Syu unzip
    unzip arch-setup.zip
    cd arch-setup
    ./install.sh
    reboot

Wi-Fi with no connection yet: `nmtui` (NetworkManager) or `iwctl` (iwd).

If your user has no sudo rights, run as root:

    pacman -S sudo
    usermod -aG wheel YOURNAME
    EDITOR=nano visudo      # uncomment the %wheel line

## 3. After login
- `sudo tailscale up` and open the link it prints
- Syncthing: http://127.0.0.1:8384
- Docker: `docker run hello-world`
- Wallpapers go in `~/Pics/Wallpapers` (Super+Alt+W)
- Prayer and alarm sound: put `adan.mp3` in `~/Music` (without it you only get a notification)
- Pywalfox: open Firefox, click the Pywalfox icon, choose "Fetch Pywal colors"
- Obsidian, if installed: turn on the `system-theme` CSS snippet

## New keys
Super+L lock (also after 10 idle minutes), Print area screenshot to clipboard,
Shift+Print full screenshot, volume / media / brightness keys.

## Note
Members of the `docker` group have root-equivalent access.
