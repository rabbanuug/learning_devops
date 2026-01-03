# install GUI with recommended apps
sudo apt update
sudo apt install ubuntu-desktop

# install GUI without recommended apps
sudo apt update
sudo apt install --no-install-recommends ubuntu-desktop

# if bloatware installed, then start fresh
sudo apt purge ubuntu-desktop ubuntu-desktop-minimal
sudo apt autoremove --purge
sudo apt install --no-install-recommends ubuntu-desktop
