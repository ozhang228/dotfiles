set -e
if command -v yay >/dev/null 2>&1; then
echo "yay already present"
exit 0
fi

sudo pacman -S --needed --noconfirm base-devel git
rm -rf "$HOME/yay-bin"
git clone https://aur.archlinux.org/yay-bin.git "$HOME/yay-bin"
(
cd "$HOME/yay-bin"
makepkg --noconfirm
sudo pacman -U --noconfirm $(ls yay-bin-*.pkg.tar.zst | grep -v debug)
)
rm -rf "$HOME/yay-bin"
echo "yay installed"
