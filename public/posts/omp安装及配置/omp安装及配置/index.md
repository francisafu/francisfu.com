# OMP安装及配置


目前我基本都在使用 OMP。在此对 Windows 系统上的 OMP 安装过程作一记录。

<!--more-->

## 1. 安装 PowerShell 7

首先检查当前是否已经安装 PowerShell 7：

```powershell
pwsh -v
```

如果尚未安装，可以通过 WinGet 查询安装包：

```powershell
winget search Microsoft.PowerShell
```

确认安装包后，执行以下命令进行安装：

```powershell
winget install --id Microsoft.PowerShell --source winget
```

安装完成后，启动 PowerShell 7：

```powershell
pwsh
```

在 PowerShell 中查看当前版本：

```powershell
$PSVersionTable
```

后续可以使用 WinGet 更新 PowerShell 7：

```powershell
winget upgrade --id Microsoft.PowerShell --silent
```

## 2. 安装 Maple Mono Nerd Font

为了让 OMP 正常显示图标，需要安装 Nerd Font 版本的字体。这里使用 [Maple Font](https://github.com/subframe7536/maple-font)。

打开 [Maple Font Releases](https://github.com/subframe7536/maple-font/releases/latest)，直接下载 **`MapleMono-NF-CN-unhinted.zip`**。该版本同时包含中文字形和 Nerd Font 图标。下载后解压并安装字体文件。

## 3. 安装 WezTerm Nightly

打开 [WezTerm 官网](https://wezterm.org/)，进入 [Windows 下载页面](https://wezterm.org/install/windows.html)。

请务必安装 **Nightly** 版本，而不是稳定版。可以直接下载 [WezTerm Nightly Windows 安装程序](https://github.com/wezterm/wezterm/releases/download/nightly/WezTerm-nightly-setup.exe)，下载完成后运行安装程序即可。

## 4. 配置 WezTerm

下载 [wezterm-config](https://github.com/francisafu/wezterm-config) 配置仓库。在 PowerShell 中进入该仓库的根目录，然后依次执行 README 中的以下两条命令：

```powershell
New-Item -ItemType Directory -Force "$env:USERPROFILE\.config\wezterm" | Out-Null
Copy-Item -Recurse -Force ".\wezterm\*" "$env:USERPROFILE\.config\wezterm\"
```

配置文件会被复制到 `%USERPROFILE%\.config\wezterm\`，复制完成后即完成 WezTerm 配置。

## 5. 启用 WSL 功能

对于从未使用过 WSL 的 Windows 11 机器，需要先启用 WSL 功能。此步骤**只安装并启用 WSL，不安装任何 Linux 发行版**。

以管理员身份打开 PowerShell，执行：

```powershell
wsl --install --no-distribution
```

命令执行完成后重启电脑。重启后，更新 WSL：

```powershell
wsl --update
```

最后检查 `wslc` 的情况：

```powershell
wslc --version
```

Linux 发行版的安装将在后续步骤中单独进行。

### 附：卸载发行版（仅作记录，非安装步骤）

以下命令仅用于记录如何卸载 WSL 发行版，**不属于上述安装流程，安装时无需执行**。

首先列出已安装的发行版，查看需要卸载的发行版名称：

```powershell
wsl --list --verbose
```

关闭所有正在运行的 WSL 发行版：

```powershell
wsl --shutdown
```

注销指定的发行版，将占位内容替换为第一步查到的名称：

```powershell
wsl --unregister <第一步查到的发行版名称>
```

> **注意：** 注销发行版会永久删除该发行版及其中的数据，请谨慎操作。

## 6. 设置 WSL Config

在 Windows 用户目录下创建或编辑 `.wslconfig` 文件，写入以下全局配置：

```ini
# ============================================================
# WSL2 全局配置 —— 适用于：NAT 网络模式 + 宿主机透明代理
# ============================================================

[wsl2]

# ---------- 资源限制 ----------
memory=8GB                  # 和默认值一样
swap=4GB                    # 默认 2GB
processors=8                # 不设则使用全部逻辑核心

# ---------- 虚拟化与磁盘 ----------
nestedVirtualization=true   # 嵌套虚拟化
defaultVhdSize=50GB         # 虚拟磁盘容量上限；仅对新建发行版生效

# ---------- 网络与代理 ----------
autoProxy=false             # 禁止把 Windows 系统代理同步成 WSL 环境变量，透明代理时保证只有一条出网路径
localhostForwarding=true    # NAT 模式下 Windows 访问 WSL 端口
dnsTunneling=true           # DNS 走 vsock 直接交给 Windows 解析器
dnsProxy=true               # 旧机制，dnsTunneling 开启时不生效，留作回退

[experimental]

# ---------- 实验性功能 ----------
autoMemoryReclaim=gradual   # 空闲时逐步回收页缓存
sparseVhd=true              # 删文件后虚拟磁盘自动缩小；仅对新建发行版生效
hostAddressLoopback=false   # 镜像模式专属，NAT 下无效果
bestEffortDnsParsing=false  # 故障排除选项，遇到特定域名解析不了时再开
```

## 7. 安装 Ubuntu 发行版

在 Windows PowerShell 中执行以下命令，安装 Ubuntu：

```powershell
wsl --install -d Ubuntu
```

安装完成后启动 Ubuntu，在 Ubuntu 终端中查看发行版信息：

```bash
lsb_release -a
```

编辑 `/etc/wsl.conf`：

```bash
sudo nano /etc/wsl.conf
```

写入以下配置：

```ini
[boot]
systemd=true

[automount]
enabled=false

[interop]
enabled=false
appendWindowsPath=false
```

保存文件后，在 Windows PowerShell 中关闭 WSL：

```powershell
wsl --shutdown
```

然后重新启动默认发行版，使配置生效：

```powershell
wsl
```

### APT 换源

在 Ubuntu 终端中执行以下命令，备份软件源配置并替换为清华大学镜像源，然后更新软件包并安装 `unzip`：

```bash
sudo cp /etc/apt/sources.list.d/ubuntu.sources /etc/apt/sources.list.d/ubuntu.sources.bak
sudo sed -i 's|http://archive.ubuntu.com/ubuntu/|https://mirrors.tuna.tsinghua.edu.cn/ubuntu/|g; s|http://security.ubuntu.com/ubuntu/|https://mirrors.tuna.tsinghua.edu.cn/ubuntu/|g' /etc/apt/sources.list.d/ubuntu.sources
sudo apt update
sudo apt upgrade -y
sudo apt install unzip -y
```

### 检查 Bash-completion

确认 Bash-completion 已安装：

```bash
dpkg -s bash-completion 2>/dev/null | grep -E '^(Status|Version)'
```

输出中应包含：

```text
Status: install ok installed
```

确认 Bash-completion 已启用：

```bash
type _init_completion 2>/dev/null | head -1
```

应输出：

```text
_init_completion is a function
```

## 8. 安装 ble.sh Nightly

安装构建所需的依赖，并准备源码目录：

```bash
sudo apt install -y git make gawk
mkdir -p "$HOME/.local/src"
cd "$HOME/.local/src"
```

克隆 ble.sh 源码并构建：

```bash
git clone --recursive --depth 1 --shallow-submodules \
  https://github.com/akinomyoga/ble.sh.git

make -C ble.sh
```

检查构建结果：

```bash
test -r "$HOME/.local/src/ble.sh/out/ble.sh" \
  && echo "ble.sh build succeeded"
```

安装到 `$HOME/.local`：

```bash
make -C "$HOME/.local/src/ble.sh" install PREFIX="$HOME/.local"
```

确认安装成功：

```bash
test -r "$HOME/.local/share/blesh/ble.sh" \
  && echo "ble.sh installed successfully"
```

备份现有 `.bashrc`，并显示备份文件：

```bash
cp "$HOME/.bashrc" \
  "$HOME/.bashrc.bak.$(date +%Y%m%d-%H%M%S)"

printf '%s\n' "$HOME"/.bashrc.bak.*
```

使用编辑器打开 `$HOME/.bashrc`。如果 Ubuntu 的 `.bashrc` 开头已经有以下内容：

```bash
case $- in
    *i*) ;;
      *) return;;
esac
```

可以将 ble.sh 配置放在这段代码后面：

```bash
# ble.sh: enhanced Bash line editor
if [[ $- == *i* && -r ~/.local/share/blesh/ble.sh ]]; then
    source -- ~/.local/share/blesh/ble.sh --attach=none
fi
```

然后在 `.bashrc` 最后加入：

```bash
[[ ! ${BLE_VERSION-} ]] || ble-attach
```

检查 `.bashrc` 语法：

```bash
bash -n "$HOME/.bashrc"
```

重启 Bash：

```bash
exec bash
```

确认 ble.sh 已加载：

```bash
printf 'ble.sh version: %s\n' "$BLE_VERSION"
```

ble.sh 加载后会提供 `ble-update` 命令，后续可使用以下命令更新：

```bash
ble-update
```

## 9. 安装 Starship

下载并运行 Starship 安装脚本，安装完成后删除临时脚本：

```bash
curl -sS https://starship.rs/install.sh -o /tmp/starship-install.sh
sh /tmp/starship-install.sh
rm /tmp/starship-install.sh
```

修改 `$HOME/.bashrc`，在最后一行的 `ble-attach` 配置之前加入：

```bash
# Starship prompt
if command -v starship >/dev/null 2>&1; then
   eval "$(starship init bash)"
fi
```

检查 `.bashrc` 语法并重新加载 Bash：

```bash
bash -n "$HOME/.bashrc" && exec bash
```

验证 Starship 安装：

```bash
starship --version
```

应用 Catppuccin Powerline 预设：

```bash
starship preset catppuccin-powerline -o "$HOME/.config/starship.toml"
```

打开 `~/.config/starship.toml`，找到 `[line_break]` 配置段。默认配置为：

```toml
[line_break]
disabled = true
```

将 `true` 改为 `false`：

```toml
[line_break]
disabled = false
```

保存后，重新加载 Bash：

```bash
exec bash
```

## 10. 安装 uv

安装 uv：

```bash
curl -LsSf https://astral.sh/uv/install.sh | sh
```

加载环境变量并检查安装版本：

```bash
source $HOME/.local/bin/env
uv --version
```

创建 uv 配置目录并编辑配置文件：

```bash
mkdir -p ~/.config/uv
nano ~/.config/uv/uv.toml
```

写入以下配置，将清华大学 PyPI 镜像设为默认软件源：

```toml
[[index]]
url = "https://pypi.tuna.tsinghua.edu.cn/simple"
default = true
```

保存后检查配置内容：

```bash
cat ~/.config/uv/uv.toml
```

## 11. 安装 Node.js

使用 nvm 安装脚本：

```bash
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash
source ~/.bashrc
command -v nvm
```

配置 Node.js 下载镜像并重新加载 `.bashrc`：

```bash
echo 'export NVM_NODEJS_ORG_MIRROR=https://npmmirror.com/mirrors/node' >> ~/.bashrc
source ~/.bashrc
```

安装最新的 LTS 版本，并检查 Node.js 和 npm 版本：

```bash
nvm install --lts
node -v
npm -v
```

将 npm 软件源设置为 npmmirror，并检查配置：

```bash
npm config set registry https://registry.npmmirror.com
npm config get registry
```

配置 pnpm 的安装脚本权限并全局安装 pnpm：

```bash
npm config set allow-scripts=pnpm --location=user
npm install -g pnpm
```

最后将 pnpm 软件源同样设置为 npmmirror：

```bash
pnpm config set registry https://registry.npmmirror.com
```

## 12. 其他设置

### 配置字体

创建用户字体目录：

```bash
mkdir -p ~/.local/share/fonts
```

将所需的字体文件复制到该目录，然后刷新字体缓存：

```bash
fc-cache -fv
```

检查 Arial、Times 和 Maple 字体是否已被系统识别：

```bash
fc-list | grep -i -E "arial|times|maple"
```

### 安装 Leaf

执行 Leaf 安装脚本：

```bash
curl -fsSL https://raw.githubusercontent.com/RivoLink/leaf/main/scripts/install.sh | sh
```

验证安装：

```bash
leaf --version
```

## 13. 安装 OMP

执行 OMP 安装脚本：

```bash
curl -fsSL https://omp.sh/install | sh
```

安装完成后，检查 OMP 版本：

```bash
omp --version
```

至此，OMP 及其所需环境的安装和配置完成。


---

> 作者: [Francis Fu](https://francisfu.com/)  
> URL: https://francisfu.com/posts/omp%E5%AE%89%E8%A3%85%E5%8F%8A%E9%85%8D%E7%BD%AE/omp%E5%AE%89%E8%A3%85%E5%8F%8A%E9%85%8D%E7%BD%AE/  

