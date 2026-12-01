# Dusk 🌸

[English](README.md) · 中文

蓝粉配色的终端全家桶：一明一暗两个 iTerm2 主题、开箱即用的 zsh 环境，加上一套日常和远程快捷命令。macOS 和 Linux 通用。


![preview](docs/preview.svg)

## 安装

```bash
git clone https://github.com/liuxiaZzz/dusk-term.git ~/.dusk
~/.dusk/install.sh
```

安装时会问你两个问题（直接回车就是默认值）：

| 问题 | 选项 |
|---|---|
| 风格 | **经典**：Dusk Light + Dusk Dark，5% 透明 · **玻璃**：Dusk Glass Light + Glass Dark，毛玻璃 |
| 本机和远程 | **分开**：本机浅色，ssh 到服务器自动换深色 · **全深色** · **全浅色** |

也可以直接用参数跳过提问：`--style classic|glass`、`--mode split|dark|light`，或 `-y` 全用默认。

装完新开一个终端（或 `exec zsh`），输入 `dusk` 打开命令面板，所有功能都在里面。

macOS 上再做一步：iTerm2 → **Settings → Profiles** → 选安装结束时提示的配置文件 → **Other Actions… → Set as Default**。

### 和 GCR 或你自己的配置共存

dusk 不会抢已经被占用的命令名：如果 GCR、oh-my-zsh 插件或你自己的 alias 已经定义了 `rm`、`pid`、`gitps` 等，就保留原来的版本，安装界面会列出这些名字，`dusk help` 里也能看到。想改用 dusk 的版本，在 `~/.zshrc` 的 dusk 区块前加一行 `DUSK_OVERRIDE=1`。

GCR 更新只会覆盖它自己的文件，dusk 放在 `~/.config/dusk`，互不影响。

> 建议 clone 到 `~/.dusk`，以后 `dusk update` 就能一键更新。

### 本机和服务器

同一条命令在两边都能用，脚本会自动判断角色：

| | 本机（macOS） | 服务器（Linux） |
|---|---|---|
| iTerm2 主题、远程自动切主题、一键进 tmux | ✓ | – |
| p10k 蓝粉配色、欢迎面板 | ✓ | ✓ |
| shell 环境、日常命令、`listen`、docker 辅助 | ✓ | ✓ |
| 传文件 | `tssh`（拖拽上传） | `trz` / `tsz`、`upload` / `download` |

需要时可以手动指定：`--role local` 或 `--role server`。

### 只装一部分

四个模块可以自由组合：

```bash
~/.dusk/install.sh --modules theme,tools      # 只要主题和日常命令
~/.dusk/install.sh --no-deps                  # 不下载任何依赖（服务器离线时）
~/.dusk/install.sh --themes-only              # 只装 iTerm2 主题
~/.dusk/install.sh --tmux-host me@server      # 一键进服务器 tmux（命令默认叫 tm）
```

| 模块 | 内容 |
|---|---|
| `shell` | oh-my-zsh + powerlevel10k + 自动补全建议 + 语法高亮，fzf，zoxide（`j` 跳目录） |
| `theme` | 四个 iTerm2 主题、p10k 蓝粉配色、远程自动切主题、一键进 tmux |
| `tools` | 回收站式 `rm`、git 缩写、磁盘/进程/端口/权限等小工具 |
| `remote` | SSH 端口转发 `listen`、trzsz 拖拽传文件、docker 辅助 |

## 主题

| | |
|---|---|
| **Dusk Light**（浅色） | 雾灰粉底 + 墨蓝字，粉色命令、蓝色目录。 |
| **Dusk Dark**（深色） | 宝石蓝底 + 冷白字，粉点缀，5% 透明。 |
| **Dusk Glass Light**（浅色玻璃） | 冷白毛玻璃，约 38% 透明 + 强模糊，提示栏色块保持实心，像 iOS。 |
| **Dusk Glass Dark**（深色玻璃） | 深宝石蓝烟雾玻璃，约 42% 透明。 |

- 敲 `ssh` / `tssh` / `mosh` 时窗口自动切成 Dusk Dark，退出后切回原来的主题（iTerm2）。
- p10k 提示栏是六种低饱和蓝粉色块，Linux 上只要终端支持真彩色也一样。
- 色板里的"绿色"槽位是蓝色：在任何服务器上（哪怕没装 Dusk），拼对的命令都是蓝色，拼错的是粉/玫红色。

## 控制中心

新标签页会显示一个仿 iOS / macOS 的控制中心，也可以随时输入 `hud` 打开：

- 锁屏风格的大时钟（蓝→粉渐变）、日期、问候
- CPU / 内存 / 磁盘 / 电池磁贴，带 iOS 风格滑条（服务器上自动换成 GPU 或运行时长）
- 工作区（目录、git 分支和改动、conda 环境）和系统信息（主机、IP、ssh 来源）
- 一排常用快捷键胶囊

窄窗口自动变成两列；`hud -c` 是一行精简版。`DUSK_WELCOME=2` 让新标签页只显示精简版，`0` 关闭。

## 只需要记一个命令：`dusk`

直接输入 `dusk`，会弹出命令面板，列出所有功能。装了 fzf 时可以输入几个字筛选（比如"端口""主题""tmux"），回车执行；需要参数的会当场问你。执行后还会提示"下次可以直接输入：……"，用多了自然记住快捷方式。

## 看大图：`peek`

> 只想要看图功能？有一个独立的轻量版：[liuxiaZzz/peek](https://github.com/liuxiaZzz/peek)，一行安装，bash/zsh 都能用，适合直接发给同事。

像 QuPath 一样缩放浏览服务器上的病理切片和大图：**切图在服务器上完成，你在自己电脑的浏览器里看**。

```bash
peek myserver:/data/slides       # 浏览服务器上的文件夹（缩略图网格，点开即看）
peek myserver:/data/a.svs        # 直接打开一张
peek myserver:/data/a.svs cells.geojson   # 叠上 GeoJSON（QuPath 导出、CellViT 结果等）
peek ~/Pictures                     # 本机的图片也行
```

- 滚轮缩放、拖动平移，右下角小地图；← / → 上一张 / 下一张，Esc 回文件夹，`0` 适应窗口，`f` 全屏
- ◐（`b`）像 QuPath 一样调亮度、对比度、Gamma、饱和度，只改显示
- **GeoJSON 叠加层**，效果和 QuPath 一样：
  - **怎么叠上：** 和图片同名的 `.geojson` 会自动叠上（如 `a.geojson`、`a_cells.geojson`，或 CellViT 的 `a/cell_detection/cells.geojson`）；也可以把本机的 `.geojson` 拖进网页，或者在 ◇ 面板（`o`）里选文件。
  - **面板里能做什么：** 按分类开关、改颜色，切换填充（或只画轮廓），调不透明度。
  - **修改注释（`e`）：** 左上角的勾画工具条（选择、多边形、手绘、加上、挖掉、分割、删除、分类、撤销/重做、保存），注释列表里可以逐个显示或隐藏；选中后可以加上一块、挖洞或切掉一块、画线分割、删除，或者画新注释。保存时直接写回 GeoJSON 文件（原文件留一份 `.bak`）。`--outlines 文件夹 --classes "Tumor,Stroma,…"`：每张图的注释存在 `文件夹/<图片名>.geojson`，分类变成按钮，数字键 1–9 对应。
  - **查看对象：** 点一个细胞就能看它的分类和测量值。
  - **性能：** 图形在服务器上画好再传过来，上百万个细胞也流畅。需要服务器上有 numpy。
- 支持 OME-TIFF 和金字塔 TIFF（直接读里面的多分辨率层）、.svs .ndpi .mrxs .scn 等切片（显示 µm/px、比例尺和物镜倍数），以及 png / jpg / tif 等普通大图
- 服务器只需要 Python 和几个包：pillow，OME-TIFF 需要 tifffile + zarr + imagecodecs，.svs 等需要 openslide。会自动在你已有的 conda 环境里挑一个装得最全的；都没有就问你要不要装（`pip --user`，只装在你的用户目录），也可以 `peek --setup 服务器` 手动装
- 服务器上不需要装 Dusk：看图程序通过 ssh 临时传过去运行，只监听服务器本机，经 ssh 隧道到你的电脑；按 Ctrl-C 一起关掉（3 小时没人看也会自己退出）
- 服务器负责切 256 像素的小瓦片（每块几毫秒，只用 CPU），只传你屏幕上看得到的部分，所以几 GB 的切片也不卡

## 快捷命令

输入 `dusk` 随时查看。

**日常（tools）**

| 命令 | 作用 |
|---|---|
| `rm` / `del <文件>` | 移到回收站，可以恢复（macOS 用系统废纸篓，Linux 用 `~/.local/share/Trash`） |
| `delf <文件>` | 真正删除 |
| `empty_trash` | 清空回收站（会确认） |
| `gita` `gitaa` `gitb` `gitst` `gitl` `gitr` `gitpl` `gitps` | git add / add . / branch / status / log / reset / pull / push 当前分支 |
| `gitc [说明]` | 提交；不带参数会问你 |
| `gitch [分支]` | 切分支；不带参数用 fzf 选 |
| `sz` · `sz <路径> [深度]` | 看磁盘 · 看目录大小（按大小排序） |
| `szn [目录]` | 数文件个数 |
| `pid <关键词>` | 查进程；不带参数且有 NVIDIA 时显示 GPU 进程 |
| `port <端口>` | 谁在监听这个端口 |
| `pathadd <目录> [-s]` | 加到 PATH，`-s` 永久写入 |
| `mychmod` / `mychown <目录> <值>` | 递归改权限 / 所有者（会确认，必要时用 sudo） |
| `ll` `la` `l` `cl` `sc` | 列表（有 eza 时自动用 eza）/ 清屏 / 重新加载 zsh |

**远程（remote）**

| 命令 | 作用 |
|---|---|
| `listen` | 交互式 SSH 端口转发；也可以直接 `listen L 服务器 8888`（本机访问服务器的 8888） |
| `listen R 服务器 3000` · `listen D 服务器 1080` | 远程转发 · socks5 代理 |
| `tssh 服务器` | 带拖拽上传的 ssh（本机；服务器上装了 dusk 就有 trz） |
| `upload` · `download [文件]` | 在服务器上运行，弹出本地文件框上传 / 下载到本地 |
| `dps` · `dsh <容器>` · `dlog <容器>` | docker ps / 进容器 / 看日志 |
| `dockeradd [用户]` | Linux 上免 sudo 使用 docker |
| `tm` | 列出所有服务器上的 tmux 会话（窗口数、是否已连接、最近活动），选一个进入或新建。`tm 名字` 直接进默认服务器上的会话，`tm 服务器 名字` 进指定服务器，`tm 服务器` 可以是 `~/.ssh/config` 里的任何一台。列表最后的「其他服务器…」能从 `~/.ssh/config` 里挑一台新开，并顺手加入常用列表。服务器、命令名、配色用 `dusk tmux` 设置 |

**shell**

| 按键 / 命令 | 作用 |
|---|---|
| `j <关键词>` | 跳到常去的目录 |
| `Ctrl-R` · `Ctrl-T` · `Alt-C` | fzf 搜历史 · 搜文件 · 跳目录 |
| `x <压缩包>` | 解压任意格式 |
| `Esc Esc` | 给上一条命令加 `sudo` |

**管理**

| 命令 | 作用 |
|---|---|
| `dusk` | 命令面板（所有功能） |
| `hud` | 控制中心 |
| `dusk help` | 速查表 |
| `dusk update` | 拉取最新版并重新安装 |
| `dusk doctor` | 检查依赖是否齐全 |

## 语言

界面跟随系统语言：中文系统显示中文，其他显示英文。想固定一种，在 `~/.zshrc` 的 dusk 区块前加 `DUSK_LANG=zh` 或 `DUSK_LANG=en`。看图页面跟随浏览器语言。

## 换主题、改设置

装好以后随时可以改，不用重新安装：

```bash
dusk theme                 # 菜单里选风格和本机/远程配色，当前标签页立即生效
dusk theme glass split     # 或者直接说：classic|glass  split|dark|light
dusk tmux                  # 设置一键进 tmux：服务器、默认会话、命令名（默认 tm）、窗口配色
dusk tmux me@a me@b --cmd tm   # 或者直接说：可以多台服务器，第一台是默认
dusk tmux off              # 关掉
```

例如"本机浅色玻璃、远程深色玻璃"就是 `dusk theme glass split`。

**一键进 tmux 时，tmux 窗口和网关窗口颜色不一样？** iTerm2 默认让 tmux 窗口用一个单独叫 "tmux" 的配置文件。到 iTerm2 → **Settings → General → tmux**：

- 取消勾选 **Use "tmux" profile rather than profile of the connecting session**，tmux 窗口就会和 `dusk tmux` 选的配色一致，换主题也会跟着变
- 勾选 **Automatically bury the tmux client session after connecting**，连接用的网关窗口会自动藏起来唯一要手动的是 iTerm2 的默认配置文件（新开标签页用哪个）：`dusk theme` 会告诉你该把哪个设为默认。

重新运行 `install.sh` 也会记住你之前的所有选择，只改你这次明确指定的。

这些设置保存在 `~/.config/dusk/config.zsh`。其他开关可以写在 `~/.zshrc` 的 dusk 区块**之前**：

| 变量 | 默认 | 作用 |
|---|---|---|
| `DUSK_MODULES` | 安装时选的 | 例如 `DUSK_MODULES=(theme tools)` |
| `DUSK_SAFE_RM` | `1` | `0` 让 `rm` 恢复原样 |
| `DUSK_OVERRIDE` | `0` | `1` 让 dusk 的命令覆盖已被占用的同名命令 |
| `DUSK_P10K_COLORS` | `1` | `0` 保留你自己的 p10k 配色 |
| `DUSK_SYNTAX_COLORS` | `1` | 输入命令时：拼对蓝色、拼错粉色。`0` 保留原样 |
| `DUSK_BADGE` | `1` | ssh 到服务器时，窗口右上角显示一个小而淡的主机名水印。`0` 关闭 |
| `DUSK_WELCOME` | `1` | 新标签页的控制中心：`1` 完整、`2` 精简、`0` 关闭 |

## 安装脚本做了什么

- **shell 模块**：把 oh-my-zsh、powerlevel10k、两个插件 clone 到 `~/.oh-my-zsh`；fzf 装到 `~/.fzf`；zoxide 装到 `~/.local/bin`。缺 zsh/git/curl 时会尝试用 apt/dnf/yum/pacman 安装（需要 sudo）。如果你的 `~/.zshrc` 已经加载了 oh-my-zsh，就不重复加载。
- 没有 `~/.p10k.zsh` 时，复制 powerlevel10k 自带的 rainbow 配置，并套上 Dusk 的布局。
- **remote 模块**：从 GitHub Releases 下载到 `~/.local/bin`：本机下载 tssh，服务器下载 trz / tsz。
- **theme 模块（macOS）**：把两个主题放进 iTerm2 的 DynamicProfiles，实时生效，不碰你已有的配置文件。
- 把 zsh 模块复制到 `~/.config/dusk/`，在 `~/.zshrc` 末尾加一个 `# >>> dusk >>>` 区块（先备份成 `.zshrc.bak-dusk`）。

重复运行是安全的。不会自动改你的登录 shell，如果不是 zsh 会提示你 `chsh` 命令。

## 自己调颜色

主题颜色在 [`build.py`](build.py) 顶部，改完运行：

```bash
python3 build.py && ./install.sh --themes-only
```

p10k 色块在 [`zsh/modules/theme.zsh`](zsh/modules/theme.zsh) 第 1 节。

## 卸载

```bash
~/.dusk/uninstall.sh
```

oh-my-zsh、fzf 等工具会保留，脚本会告诉你它们在哪。

## 致谢

日常与远程命令的思路来自 [GCR](https://github.com/gaojunbin/GCR)（Apache-2.0），这里做了跨平台重写，并去掉了站点专用的功能，详见 [NOTICE](NOTICE)。

## License

[Apache-2.0](LICENSE)
