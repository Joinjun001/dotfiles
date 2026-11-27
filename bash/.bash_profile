#
# ~/.bash_profile
#

[[ -f ~/.bashrc ]] && . ~/.bashrc
# tty1에서 로그인하면 Hyprland 자동 실행
if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
 exec start-hyprland
fi


# Added by Toolbox App
export PATH="$PATH:/home/joinjun/.local/share/JetBrains/Toolbox/scripts"

