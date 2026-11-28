# dotfiles

Arch Linux + Hyprland 개인 설정 모음. [GNU Stow](https://www.gnu.org/software/stow/)로 홈 폴더에 심볼릭 링크를 걸어 쓴다.

새 컴퓨터에서 이 저장소만 받으면 같은 환경을 다시 만들 수 있게 하는 것이 목표다.
Arch 수동 설치(파티션, 부트로더 등)는 이 저장소 범위 밖이고, **기본 설치가 끝나 일반 계정으로 로그인한 상태**부터 다룬다.

## 기준 환경

| 항목 | 내용 |
| --- | --- |
| OS | Arch Linux (systemd-boot, ext4, 스왑 파티션 없음 → zram) |
| WM | Hyprland 0.57 — 설정 파일이 **Lua 형식**(`hyprland.lua`)인 버전 |
| CPU / GPU | AMD / NVIDIA RTX 2060 (`nvidia-open-dkms`) |
| RAM | 16GB |
| 디스크 | SSD 240GB(시스템) + HDD 1TB(`/mnt/data`, 데이터) |
| 모니터 | 왼쪽 `HDMI-A-1` 1920x1080@144 / 오른쪽 `DVI-D-1` 1920x1080@60 |
| 입력기 | fcitx5 + fcitx5-hangul, 오른쪽 Alt = 한/영 |
| 오디오 | PipeWire + WirePlumber |

## 구조

```
dotfiles/
├── bash/      → ~/.bashrc, ~/.bash_profile, ~/.inputrc
├── dock/      → ~/.config/nwg-dock-hyprland/style.css
├── flags/     → ~/.config/chrome-flags.conf, ~/.config/code-flags.conf
├── hypr/      → ~/.config/hypr/ (hyprland.lua, hypridle.conf, hyprlock.conf)
├── kitty/     → ~/.config/kitty/kitty.conf
├── matugen/   → ~/.config/matugen/ (config.toml, templates/)
├── waybar/    → ~/.config/waybar/ (config.jsonc, style.css, colors.css)
├── pkglist.txt   공식 저장소 패키지 목록
└── aurlist.txt   AUR 패키지 목록
```

각 폴더 안의 경로는 **홈 폴더 기준 실제 위치**와 같다. 예를 들어 `hypr/.config/hypr/hyprland.lua`는 `stow hypr`를 하면 `~/.config/hypr/hyprland.lua`로 링크된다.

## 설치

### 1. 저장소 받기

```bash
sudo pacman -S --needed git stow
git clone git@github.com:Joinjun001/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

SSH 키가 아직 없으면 `https://github.com/Joinjun001/dotfiles.git`로 받는다.

### 2. 패키지 설치

```bash
# 공식 저장소
sudo pacman -S --needed - < pkglist.txt

# AUR 도우미(yay)가 없으면 먼저 설치
git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
(cd /tmp/yay-bin && makepkg -si)

# AUR
yay -S --needed - < aurlist.txt
```

- `jack` 공급자를 고르라고 하면 `pipewire-jack`을 고른다 (소리를 PipeWire 하나로 유지)
- `makepkg`는 **sudo 없이** 실행한다

### 3. 설정 링크 걸기

```bash
cd ~/dotfiles
stow -n -v bash dock flags hypr kitty matugen waybar   # 미리보기 (실제로 바꾸지 않음)
stow bash dock flags hypr kitty matugen waybar
```

같은 이름의 파일이 이미 있으면(`~/.bashrc`, Hyprland가 자동 생성한 `hyprland.lua` 등) stow가 충돌을 알리고 멈춘다. 기존 파일을 백업한 뒤 다시 실행한다.

```bash
mv ~/.bashrc ~/.bashrc.bak
mv ~/.config/hypr/hyprland.lua ~/.config/hypr/hyprland.lua.bak
```

링크 해제는 `stow -D 폴더이름`.

### 4. 사용자 서비스 켜기

```bash
systemctl --user enable --now hyprpolkitagent.service
systemctl --user enable --now pipewire pipewire-pulse wireplumber
systemctl --user enable --now hypridle.service
systemctl --user enable gnome-keyring-daemon.socket
```

### 5. 저장소 밖의 시스템 설정

`/etc` 아래 파일은 stow로 관리하지 않으므로 직접 넣는다. 자세한 내용은 [시스템 설정](#시스템-설정-저장소-밖) 참고.

### 6. 배경화면 + 색 만들기

배경화면 이미지는 저작권 문제로 저장소에 넣지 않는다. 원하는 이미지를 `~/Pictures/Wallpapers/`에 두고 실행한다.

```bash
matugen image ~/Pictures/Wallpapers/이미지.jpg -m dark
```

### 7. 재로그인

`Super + M`으로 Hyprland 종료 → `exit`로 로그아웃 → 다시 로그인하면 tty1에서 Hyprland가 자동 실행된다.
(`/etc/environment`는 로그인할 때 읽히므로 Hyprland만 재시작해서는 한글 입력이 적용되지 않는다)

## 구성별 설명

### `hypr/` — Hyprland

`hyprland.lua`는 Hyprland가 자동 생성한 기본 설정 위에 필요한 부분만 덧붙인 형태다. 위쪽에서 변수를 정의하고, 아래 단축키에서 그 변수를 쓴다.

```lua
local terminal    = "kitty"
local fileManager = "thunar"
local menu        = "fuzzel"
```

프로그램을 바꾸려면 단축키 줄은 그대로 두고 이 변수만 바꾼다. 저장하면 Hyprland가 자동으로 다시 읽는다.

| 항목 | 설정 |
| --- | --- |
| 자동 실행 | `waybar`, `mako`, `awww-daemon`, `mpvpaper`, `fcitx5 -d`, `nwg-dock-hyprland` |
| 배경화면 | 정지 이미지는 `awww`(matugen이 설정), 그 위에 `mpvpaper`로 반복 영상(`~/Pictures/Wallpapers/rdr2_sunset_loop_hq.mp4`). `pkill mpvpaper`하면 정지 이미지로 돌아감 |
| 블러 | `hl.layer_rule`로 waybar 뒤 배경 흐리게 (`ignore_alpha`로 투명한 부분은 제외) |
| 모니터 | `hl.monitor`로 좌우 배치 + 한성 모니터 144Hz 지정 |
| 키보드 | `kb_options = "korean:ralt_hangul"` — 오른쪽 Alt를 XKB 단계에서 Hangul 키로 바꿈 |
| 창 규칙 | `thunar`(1100x700), `pavucontrol`(800x550)은 떠 있는 창 + 화면 가운데 |
| 스크린샷 | `grim` + `slurp` → 클립보드 복사와 `~/Pictures/Screenshots/` 저장을 동시에 |
| 잠금 | `hyprlock` (기본 예제 설정 그대로) |
| 자리 비움 | `hypridle` — 5분 뒤 잠금, 5분 30초 뒤 모니터 끄기 |

> **모니터 이름은 컴퓨터마다 다르다.** 다른 PC에서 쓸 때는 `hyprctl monitors`로 이름과 지원 해상도(`availableModes`)를 확인하고 `output`, `mode`, `position`을 고친다. 이름을 지정하지 않은 모니터는 `output = ""` 기본 블록이 적용된다.

> `hypridle`은 노트북용 예제에서 밝기 조절·키보드 백라이트·자동 절전을 뺐다. 데스크톱 + NVIDIA에서는 절전 후 화면이 안 돌아오는 경우가 많아서 잠금과 모니터 끄기만 남겼다.

### `bash/` — 셸

| 파일 | 내용 |
| --- | --- |
| `.bash_profile` | tty1에서 로그인하면 `exec start-hyprland` (다른 TTY는 복구용으로 남김) |
| `.bashrc` | 셸 프롬프트, 별칭, PATH (`~/.local/bin` — Claude Code / Codex CLI용) |
| `.inputrc` | `set bell-style none` — 빈 줄에서 백스페이스 누를 때 나는 터미널 벨 끄기 |

### `kitty/` — 터미널

터미널 벨 소리와 화면 깜빡임을 끈다. `.inputrc`는 내 컴퓨터의 bash에만 적용되므로, SSH로 접속한 서버가 보내는 벨까지 막으려면 kitty 쪽 설정이 필요하다. 설정을 바꾼 뒤에는 kitty 창을 모두 닫고 다시 열어야 적용된다.

### `flags/` — Chrome · VS Code 실행 옵션

Electron/Chromium 계열 앱을 Wayland로 실행하고 fcitx5 한글 입력을 켠다. 없으면 글자가 흐릿하거나 한글 입력이 안 된다.

| 파일 | 옵션 |
| --- | --- |
| `chrome-flags.conf` | `--ozone-platform=wayland` `--enable-wayland-ime` `--wayland-text-input-version=3` |
| `code-flags.conf` | `--ozone-platform=wayland` `--enable-wayland-ime` |

### `dock/` — nwg-dock-hyprland

타일링 WM에는 최소화 개념이 없어서 macOS 같은 독을 화면 아래에 띄운다. 반투명 배경 + 둥근 모서리 + 마우스를 올리면 살짝 밝아지는 스타일.

실행 옵션은 `hyprland.lua`의 자동 실행에 있다: `-x`(배타 영역: 항상 보이고 타일 창이 독 위까지만 늘어나 겹치지 않음) `-o HDMI-A-1`(왼쪽 메인 모니터에 고정. 독 하나는 모니터 하나에만 뜸) `-i 48`(아이콘 크기) `-mb 10`(아래 여백) `-nolauncher`(앱 목록 버튼 숨김).

`Super + D`로 켜고 끈다. nwg-dock은 같은 명령을 다시 실행하면 토글 신호를 보내지만 `-x` 모드에서는 숨지 않아서, `pkill -f '^nwg-dock-hyprland' || nwg-dock-hyprland ...`(떠 있으면 끄고 없으면 띄우기)로 직접 구현했다.
고정한 앱 목록은 `~/.cache/nwg-dock-pinned`에 저장되며 이 저장소에는 포함하지 않았다.

### `waybar/` — 상단 바

기본 설정(`/etc/xdg/waybar`)을 복사해서 고친 것. 바 자체는 투명하고 가운데·오른쪽 묶음만 떠 있는 반투명 알약으로 보인다.

| 위치 | 모듈 |
| --- | --- |
| 왼쪽 | 비움. 모니터마다 창 2개를 나란히 쓰고 워크스페이스는 거의 안 바꿔서 워크스페이스 표시는 뺐다 (`Super + 숫자` 이동은 그대로 됨) |
| 가운데 | 지금 창 제목. 창이 없으면 칸이 사라짐 |
| 오른쪽 | 독 켜고 끄기 버튼(`Super + D`와 같음), 잠금 방지, 볼륨, CPU, 메모리, 온도, 네트워크, 날짜, 시계, 트레이 |

- **색은 전부 `colors.css`에서 가져온다.** 이 파일은 matugen이 배경화면에서 뽑아 만든 것이라 직접 고치지 않는다
- CPU·메모리가 높거나 음소거일 때만 경고색이 뜬다 (`states`, `.muted`)
- 아이콘은 Nerd Font(`ttf-jetbrains-mono-nerd`) 문자. 편집기에서 빈칸처럼 보여도 지우지 않는다
- 고친 뒤에는 `pkill waybar && hyprctl dispatch 'hl.dsp.exec_cmd("waybar")'`로 다시 띄운다. 안 뜨면 터미널에서 `waybar`를 직접 실행하면 에러 줄을 알려 준다

### `matugen/` — 배경화면에서 색 뽑기

```bash
matugen image ~/Pictures/Wallpapers/이미지.jpg -m dark
```

이 한 줄로 세 가지가 된다.

1. `awww`로 배경화면 바꾸기 (원이 퍼지는 `grow` 전환)
2. `templates/waybar-colors.css`의 빈칸(`{{colors.primary.default.hex}}` 등)을 배경화면 색으로 채워 `~/.config/waybar/colors.css` 생성
3. `pkill -SIGUSR2 waybar`로 waybar가 새 색을 다시 읽음

다른 프로그램(kitty, hyprlock 등)도 색을 맞추고 싶으면 `templates/`에 템플릿을 추가하고 `config.toml`에 `[templates.이름]`을 추가한다.

### 새 설정 시험하기 (`test.lua`)

`hyprland.lua`는 중간에 한 줄만 틀려도 그 아래 설정(모니터 배치 등)이 전부 적용되지 않는다. 그래서 새 설정은 `hypr/.config/hypr/test.lua`에서 먼저 시험한다. `hyprland.lua` 맨 끝에서 `pcall(require, "test")`로 불러오기 때문에 여기서 에러가 나도 메인 설정은 유지되고, 에러는 화면 위 빨간 창으로 뜬다.

1. `test.lua`에 새 설정을 적고 저장
2. `hyprctl reload` — `test.lua`는 저장해도 자동으로 다시 읽지 않는다
3. 동작 확인 + `hyprctl configerrors` (아무것도 안 나오면 정상)
4. 잘 되면 `hyprland.lua`로 옮기고 `test.lua`는 다시 비워 둔다

문제가 생기면 커밋 전 상태로 되돌린다.

```bash
cd ~/dotfiles
git diff                                         # 바뀐 내용 확인
git checkout -- hypr/.config/hypr/hyprland.lua   # 마지막 커밋 상태로 되돌리기
```

## 단축키

`Super` = 윈도우 키

| 단축키 | 동작 |
| --- | --- |
| `Super + Q` | 터미널 (kitty) |
| `Super + R` | 앱 런처 (fuzzel) |
| `Super + E` | 파일 매니저 (thunar) |
| `Super + D` | 독 켜고 끄기 (끄면 창이 화면 아래까지 늘어남) |
| `Super + C` | 현재 창 닫기 |
| `Super + V` | 떠 있는 창(floating) 전환 |
| `Super + P` | pseudo-tile |
| `Super + J` | 분할 방향 전환 |
| `Super + L` | 잠금 화면 |
| `Super + M` | Hyprland 종료 (= 로그아웃) |
| `Super + 방향키` | 창 포커스 이동 |
| `Super + 1~0` | 워크스페이스 이동 |
| `Super + Shift + 1~0` | 현재 창을 해당 워크스페이스로 보내기 |
| `Super + 마우스 휠` | 워크스페이스 앞뒤로 이동 |
| `Super + S` | 특수 워크스페이스 열기/닫기 (최소화 대용) |
| `Super + Shift + S` | 현재 창을 특수 워크스페이스로 숨기기 (최소화 대용, 화면은 그대로) |
| `Super + 왼쪽 드래그` | 창 이동 |
| `Super + 오른쪽 드래그` | 창 크기 조절 |
| `Print` | 영역 스크린샷 |
| `Shift + Print` | 전체 화면 스크린샷 |
| `오른쪽 Alt` | 한/영 전환 |
| 볼륨 · 미디어 키 | `wpctl` / `playerctl` |

## 시스템 설정 (저장소 밖)

아래는 `/etc` 등 홈 폴더 밖에 있어서 stow로 관리하지 않는 설정이다. 새로 세팅할 때 한 번씩 실행한다.

### 한글 입력 환경 변수

```bash
echo 'XMODIFIERS=@im=fcitx' | sudo tee -a /etc/environment
echo 'QT_IM_MODULE=fcitx'   | sudo tee -a /etc/environment
echo 'GLFW_IM_MODULE=ibus'  | sudo tee -a /etc/environment   # kitty용
```

그다음 `fcitx5-configtool` → `Hangul` 추가 → `Global Options` → `Trigger Input Method`에 `Hangul`만 남기기.

### zram (메모리 압축 스왑)

```bash
sudo tee /etc/systemd/zram-generator.conf << 'EOF'
[zram0]
zram-size = ram / 2
compression-algorithm = zstd
EOF
sudo systemctl daemon-reload
sudo systemctl start systemd-zram-setup@zram0.service
```

### 데이터 디스크 (HDD) 자동 마운트

```bash
sudo mkdir -p /mnt/data
echo "UUID=$(sudo blkid -s UUID -o value /dev/sda1)  /mnt/data  ext4  defaults,nofail  0 2" | sudo tee -a /etc/fstab
sudo systemctl daemon-reload && sudo mount -a   # 재부팅 전에 반드시 테스트
sudo chown $USER:$USER /mnt/data
ln -s /mnt/data ~/data
```

`/dev/sda1`은 `lsblk -f`로 확인한 실제 이름으로 바꾼다.

### 키링 (VS Code 등 토큰 보관)

```bash
printf 'auth       optional     pam_gnome_keyring.so\nsession    optional     pam_gnome_keyring.so auto_start\n' | sudo tee -a /etc/pam.d/login
```

VS Code: `Ctrl + Shift + P` → `Configure Runtime Arguments` → `argv.json`에 `"password-store": "gnome-libsecret",` 추가.

### (선택) 캐시를 HDD로

```bash
mkdir -p /mnt/data/cache/yay && yay --builddir /mnt/data/cache/yay --save
sudo mkdir -p /mnt/data/cache/pacman
sudo sed -i 's|^#CacheDir.*|CacheDir = /mnt/data/cache/pacman/|' /etc/pacman.conf
```

### 그 외 수동으로 하는 것

- **SSH 키 / `~/.ssh/config`** — 개인키와 서버 주소가 들어 있어서 저장소에 올리지 않는다
- **Git 사용자 정보** — `git config --global user.name / user.email / init.defaultBranch main`
- **JetBrains IDE** — `jetbrains-toolbox`에서 설치
- **Claude Code / Codex CLI** — 각 공식 설치 스크립트 사용

## 유지보수

### 패키지 목록 갱신

새로 설치한 패키지를 목록에 반영한다. (`-e` 직접 설치한 것만, `-n` 공식 저장소, `-m` AUR 등 외부)

```bash
pacman -Qqen > ~/dotfiles/pkglist.txt
pacman -Qqem > ~/dotfiles/aurlist.txt
```

### 새 설정 파일 추가

```bash
# 예: waybar 설정을 관리하고 싶을 때
mkdir -p ~/dotfiles/waybar/.config
mv ~/.config/waybar ~/dotfiles/waybar/.config/
cd ~/dotfiles && stow waybar
```

stow로 링크된 파일은 원본이 이 저장소에 있으므로, `~/.config/...`에서 고쳐도 바로 저장소에 반영된다. 고친 뒤 커밋만 하면 된다.

## 자주 막히는 곳

| 증상 | 원인 | 해결 |
| --- | --- | --- |
| `stow`가 `existing target is neither a link nor a directory` | 같은 이름의 실제 파일이 이미 있음 | 기존 파일을 `.bak`으로 옮기고 다시 `stow` |
| 환경 변수를 넣었는데 한글이 안 됨 | 로그아웃 없이 Hyprland만 재시작 | `exit`로 로그아웃 후 다시 로그인 |
| 오른쪽 Alt로 한영 전환할 때 Firefox 메뉴 바가 뜸 | 프로그램이 오른쪽 Alt를 일반 Alt로 인식 | `kb_options = "korean:ralt_hangul"` 확인 |
| 단축키를 누르면 터미널에 `8;9u` 같은 글자가 찍힘 | 해당 `hl.bind` 등록 실패 | 그 줄의 Lua 문법 확인 |
| waybar 아이콘이 □로 보임 | Nerd Font 없음 | `ttf-jetbrains-mono-nerd` 설치 후 waybar 다시 띄우기 |
| waybar 아이콘 자리가 비어 있음 | 설정 파일의 Nerd Font 문자가 지워짐 | `config.jsonc`의 `format`에 아이콘 문자 다시 넣기 (`\uf028` 같은 코드로 넣으면 안전) |
| 마우스가 모니터 바깥쪽으로 넘어감 | 모니터 좌우 좌표가 반대 | `hl.monitor`의 `position` 수정 |
| Hyprland 설정을 잘못 고쳐 안 켜짐 | `hyprland.lua` 오류 | `Ctrl + Alt + F2`로 tty2에 로그인해서 수정 |
| 잠금 화면이 풀리지 않음 | hyprlock 오류 | `Ctrl + Alt + F2` → 로그인 → `pkill -USR1 hyprlock` → `Ctrl + Alt + F1` |
| VS Code에서 `An OS keyring couldn't be identified` | 키링 미설치 또는 `argv.json` 미설정 | [키링](#키링-vs-code-등-토큰-보관) 참고 |
| `claude` / `codex`가 `command not found` | `~/.local/bin`이 PATH에 없음 | `.bashrc`의 PATH 확인 후 터미널 새로 열기 |
