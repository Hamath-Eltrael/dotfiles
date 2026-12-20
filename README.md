# dotfiles
my dotfiles

# IMPORTANT (THIS might BREAK STUFF):
# I switched from i3 with X11 to Sway with Wayland!

## Adding my Repo
For some of the packages it might be necessary to add my personal Repo (if you don't know me personaly, this will not be for you!) or to get them some otherway, like the AUR (see the Arch Wiki for important info and Securitiy-Warnings)

## Programms "needed(?)"
 - android-udev
 - ark
 - audacity
 - autotiling
 - avisynthplus
 - awesome-terminal-fonts
 - base
 - base-devel
 - bind
 - cups
 - cups-pdf
 - dhcpcd
 - distrobox
 - dolphin
 - dolphin-plugins
 - easyeffects
 - eza
 - fastfetch
 - feh
 - firefox
 - fwupd
 - game-devices-udev
 - git
 - gnome-keyring
 - gptfdisk
 - grim
 - hamath-repo-keyring
 - htop
 - inetutils
 - iperf
 - isoimagewriter
 - kalk
 - kitty
 - less
 - lib32-vkd3d
 - libreoffice-fresh
 - linux
 - linux-firmware
 - man-db
 - mariadb
 - mkvtoolnix-gui
 - mpv
 - mtr
 - mullvad-vpn
 - neovim
 - nethogs
 - networkmanager
 - openssh
 - otf-font-awesome
 - pacman-contrib
 - pavucontrol
 - perl-image-exiftool
 - pipewire
 - pipewire-alsa
 - pipewire-jack
 - pipewire-pulse
 - podman
 - powerline
 - powerline-fonts
 - poxml
 - qdirstat
 - ranger
 - reflector
 - rsync
 - samba
 - sane
 - smartmontools
 - sshfs
 - sway
 - sway-contrib
 - swaybg
 - swayidle
 - swaylock
 - swaync
 - system-config-printer
 - systemd-numlockontty
 - tree
 - ttf-hack
 - ttf-hack-nerd
 - ufw
 - unrar
 - vim
 - vkd3d
 - w3m
 - waybar
 - wayland-utils
 - wget
 - wine-gecko
 - wine-mono
 - winetricks
 - wl-clipboard
 - wmenu
 - wpa_supplicant
 - xdg-desktop-portal-wlr
 - xorg-xwayland
 - yt-dlp
 - ligth (AUR!)
 - & posibly, probably more

## For Devices with Wi-Fi
 - networkmanager (enable this with `systemctl`)
 - wpa_supplicant (enable this with `systemctl`)

Maker sure thet dhcpcd is disabled in `systemctl`. Then you can connect to networks with `nmtui`. And it should even reconnect automatically, theoretically.


## Before copying into the Home Directory:
Additionally, it is imperative that you ensure that the folders `.git` and `.gitignore` are not copied to the home directory.


## Things to do, after putting files into the Home Direcotry & installing everything:

Make sure that the owner of the Home Directory is the owner of the files. If not, it's easiest to **login as that user** and executing: 
```
sudo chown -R $(whoami) dateiname
```

Use reflector ```reflector``` to generate the mirrorlist and put it into the right place (according to the Arch Wiki).


Activate numlock uppon reaching the tty(from systemd-numlockontty(AUR))
```
sudo systemctl enable numLockOnTty
```
While you're at it also enable other autostart stuff (some might already be - autostart is generally handled via systemd see ```~/.config/systemd/user/``` for available autostarts and inside the two directories there is what is activated (use ```systemctl``` to change it, don't do so manually!)

## Afterwards you might want to reboot.
