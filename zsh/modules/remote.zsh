# modules/remote.zsh — SSH port forwarding, trzsz file transfer, docker helpers (macOS + Linux)
# Ideas adapted from GCR (https://github.com/gaojunbin/GCR, Apache-2.0); rewritten. See NOTICE.

# ─── listen: SSH port forwarding ─────────────────────────────────────────────
#   listen L <host> <remote_port> [local_port]   use a remote service at localhost:<local_port>
#   listen R <host> <local_port> [remote_port]   expose a local service on the remote host
#   listen D <host> <local_port>                 SOCKS5 proxy through <host>
#   listen                                       interactive
_dk_listen() {
  local mode=$1 host=$2 a=$3 b=$4
  if [[ -z $mode ]]; then
    print "  [L] ${${DUSK_ZH:+本地转发：在本机访问远程端口}:-local: reach a remote port from here}"
    print "  [R] ${${DUSK_ZH:+远程转发：让远程访问本机端口}:-remote: let the remote host reach a port here}"
    print "  [D] ${${DUSK_ZH:+动态转发：通过远程做 socks5 代理}:-dynamic: socks5 proxy through the remote host}"
    read -r "mode?${${DUSK_ZH:+模式 (L/R/D，默认 L)}:-Mode (L/R/D, default L)}: "; mode=${mode:-L}
    local hosts=$(awk 'tolower($1)=="host" {for (i=2;i<=NF;i++) if ($i !~ /[*?]/) printf "%s ", $i}' ~/.ssh/config 2>/dev/null)
    [[ -n $hosts ]] && _dk_dim "${${DUSK_ZH:+已知主机}:-Known hosts}: $hosts"
    read -r "host?${${DUSK_ZH:+主机}:-Host}: "
    case ${mode:u} in
      L) read -r "a?${${DUSK_ZH:+远程端口}:-Remote port}: "; read -r "b?${${DUSK_ZH:+本地端口 (默认同远程)}:-Local port (default: same)}: " ;;
      R) read -r "a?${${DUSK_ZH:+本地端口}:-Local port}: "; read -r "b?${${DUSK_ZH:+远程端口 (默认同本地)}:-Remote port (default: same)}: " ;;
      D) read -r "a?${${DUSK_ZH:+本地 socks5 端口}:-Local socks5 port}: " ;;
    esac
  fi
  [[ -n $host && -n $a ]] || { print "${${DUSK_ZH:+用法}:-usage}: listen L|R|D <host> <port> [port]"; return 1 }
  b=${b:-$a}
  case ${mode:u} in
    L) _dk_blue "→ http://localhost:$b   (Ctrl-C ${${DUSK_ZH:+结束}:-to stop})"
       print "$ ssh -N -L localhost:$b:localhost:$a $host"
       command ssh -N -L localhost:$b:localhost:$a $host ;;
    R) print "$ ssh -N -R localhost:$b:localhost:$a $host"
       command ssh -N -R localhost:$b:localhost:$a $host ;;
    D) _dk_blue "→ socks5://localhost:$a   (Ctrl-C ${${DUSK_ZH:+结束}:-to stop})"
       print "$ ssh -N -D $a $host"
       command ssh -N -D $a $host ;;
    *) print "${${DUSK_ZH:+模式只能是 L / R / D}:-mode must be L, R or D}"; return 1 ;;
  esac
}

_dk_bind listen _dk_listen

# ─── trzsz: drag-and-drop upload / download over ssh ────────────────────────
(( $+commands[tssh] )) && _dk_bind tssh 'tssh --dragfile'

_dk_upload() {                                  # run on the server: upload  /  upload -d (folder)
  (( $+commands[trz] )) || { print "${${DUSK_ZH:+需要 trzsz（install.sh 的 remote 模块会安装）}:-needs trzsz (the installer remote module sets it up)}"; return 1 }
  if [[ $1 == -d ]]; then trz -d; else trz "$@"; fi
}
_dk_download() {                                # run on the server: download file...  /  download (pick)
  (( $+commands[tsz] )) || { print "${${DUSK_ZH:+需要 trzsz（install.sh 的 remote 模块会安装）}:-needs trzsz (the installer remote module sets it up)}"; return 1 }
  if (( $# )); then tsz -d "$@"; return; fi
  local f
  if (( $+commands[fzf] )); then f=$(command ls -A | fzf --prompt='download> ') || return
  else select f in *(N); do break; done; fi
  [[ -n $f ]] && tsz -d "$f"
}

_dk_bind upload _dk_upload
_dk_bind download _dk_download

# ─── docker ──────────────────────────────────────────────────────────────────
if (( $+commands[docker] )); then
  _dk_bind dps 'docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"'
  _dk_dsh() {                                   # dsh web   /   dsh web zsh
    [[ -n $1 ]] || { print "${${DUSK_ZH:+用法}:-usage}: dsh <container> [shell]"; return 1 }
    if [[ -n $2 ]]; then docker exec -it "$1" "$2"
    else docker exec -it "$1" sh -c 'command -v bash >/dev/null && exec bash || exec sh'; fi
  }
  _dk_dlog() { [[ -n $1 ]] || { print "${${DUSK_ZH:+用法}:-usage}: dlog <container>"; return 1 }; docker logs -f --tail 200 "$1" }
  _dk_dockeradd() {                             # Linux: let a user run docker without sudo
    [[ $OSTYPE == linux* ]] || { print "${${DUSK_ZH:+只在 Linux 上需要（macOS 的 Docker Desktop 不用）}:-only needed on Linux (Docker Desktop on macOS does not need it)}"; return 0 }
    local u=${1:-$USER}
    sudo usermod -aG docker "$u" && print "$u ${${DUSK_ZH:+已加入 docker 组，重新登录后生效}:-added to the docker group; log in again to apply}"
  }
  _dk_bind dsh _dk_dsh; _dk_bind dlog _dk_dlog; _dk_bind dockeradd _dk_dockeradd
fi

# ─── peek: zoom into huge images like QuPath; tiles are cut where the files are ──
#   peek host:/data/slides      browse a folder on a server in your local browser
#   peek host:/data/a.svs       open one image (whole-slide .svs .ndpi .mrxs …, or png/jpg/tif)
#   peek host:/data/a.svs cells.geojson   …with GeoJSON shapes on top (QuPath, CellViT …);
#                               a .geojson named like the image loads by itself, or drop one on the page
#   peek ~/Pictures             a local folder or file
#   peek --setup [host]         install what it needs there (pip --user: pillow, openslide, tifffile)
# Needs nothing installed on the server beyond Python + those packages: the viewer is sent
# over ssh. DUSK_VIEW_PYTHON picks a specific interpreter.
: ${DUSK_VIEW_PYTHON:=}

# shell snippet that sets $PY to a Python with Pillow (preferring one that also has openslide)
_dk_view_pick_py() {
  # score each candidate: Pillow is required; tifffile+zarr (OME-TIFF pyramids) and openslide
  # (.svs/.ndpi/...) add points. conda envs are included, so an existing env is reused.
  REPLY='PY=$DVP; if [ -z "$PY" ]; then best=-1; for p in "$HOME"/miniconda3/envs/*/bin/python "$HOME"/anaconda3/envs/*/bin/python "$HOME"/miniforge3/envs/*/bin/python "$HOME"/mambaforge/envs/*/bin/python "$HOME/miniconda3/bin/python3" "$HOME/anaconda3/bin/python3" "$HOME/miniforge3/bin/python3" "$HOME/mambaforge/bin/python3" "$(command -v python3)"; do [ -x "$p" ] || continue; sc=$("$p" -c "import importlib.util as u; f=u.find_spec; print((f(\"PIL\") is not None) * (1 + 4*(f(\"tifffile\") is not None and f(\"zarr\") is not None and f(\"numpy\") is not None) + 2*(f(\"openslide\") is not None)))" 2>/dev/null) || continue; [ "$sc" -gt "$best" ] && { best=$sc; PY=$p; }; [ "$sc" -ge 7 ] && break; done; fi; [ -n "$PY" ] || { echo "DUSK_VIEW_ERROR no python3 found"; exit 2; }'
}

_dk_free_port() {
  local p
  local n
  for n in {1..30}; do
    p=$(( 20000 + RANDOM % 20000 ))
    (( $+commands[lsof] )) && lsof -nP -iTCP:$p -sTCP:LISTEN >/dev/null 2>&1 && continue
    REPLY=$p; return 0
  done
  return 1
}

_dk_peek_setup() {   # _dk_peek_setup [host]
  local host=$1; _dk_view_pick_py
  local cmd="DVP=${(qq)DUSK_VIEW_PYTHON}; $REPLY; echo \"→ \$PY\"; \"\$PY\" -m pip install --user --upgrade pillow numpy tifffile imagecodecs zarr openslide-python openslide-bin"
  local where=${host:-${${DUSK_ZH:+本机}:-this computer}}
  _dk_pink "  ${${DUSK_ZH:+安装看图需要的 Python 包（pillow、openslide、tifffile）到}:-Installing the Python packages peek needs (pillow, openslide, tifffile) on} $where${${DUSK_ZH:+，只装在你的用户目录}:-, in your user folder only}"
  if [[ -n $host ]]; then command ssh -o ClearAllForwardings=yes "$host" "$cmd"
  else sh -c "$cmd"; fi
}

_dk_peek() {
  if [[ -z $1 || $1 == -h || $1 == --help ]]; then
    if [[ -n $DUSK_ZH ]]; then
      print "用法: peek 服务器:/路径      在本机浏览器里看服务器上的大图或文件夹"
      print "      peek 服务器:/图 x.geojson   再叠上 GeoJSON（QuPath 导出、CellViT 结果等）"
      print "      peek ~/本机路径        看本机的图"
      print "      peek --setup [服务器]  安装需要的 Python 包"
      print "      --outlines 文件夹      每张图的注释存在 文件夹/<图片名>.geojson（打开图时载入，新画的存进去）"
      print "      --classes A,B,C        注释用的分类，数字键 1–9 依次对应"
      print "  和图片同名的 .geojson 会自动叠上；也可以把 .geojson 拖到网页里，或按 o 打开叠加层面板"
    else
      print "usage: peek server:/path      view huge images or a folder on a server in your browser"
      print "       peek server:/image x.geojson   …with GeoJSON shapes on top (QuPath export, CellViT …)"
      print "       peek ~/local/path      view local images"
      print "       peek --setup [server]  install the Python packages it needs"
      print "       --outlines DIR         annotations of each image in DIR/<image name>.geojson (loaded, new ones saved there)"
      print "       --classes A,B,C        classes to annotate with, keys 1-9 in this order"
      print "  A .geojson named like the image loads by itself; or drop one onto the page, or press o"
    fi
    return 0
  fi
  [[ $1 == --setup ]] && { _dk_peek_setup "$2"; return }
  local script=$DUSK_DIR/viewer/dusk_view.py
  [[ -f $script ]] || { print "${${DUSK_ZH:+找不到看图程序，先运行 dusk update}:-viewer not found, run dusk update first}"; return 1 }

  local target="" a outlines=${PEEK_OUTLINES:-} classes=${PEEK_CLASSES:-}
  local -a overlays args=("$@")
  while (( $# )); do
    case $1 in
      -g|--geojson) [[ -n $2 ]] || { print "--geojson <file>"; return 1 }; overlays+=("$2"); shift 2; continue ;;
      --outlines) [[ -n $2 ]] || { print "--outlines <folder>"; return 1 }; outlines=$2; shift 2; continue ;;
      --classes) [[ -n $2 ]] || { print "--classes Tumor,Stroma,…"; return 1 }; classes=$2; shift 2; continue ;;
      *.geojson|*.GEOJSON|*.json|*.JSON) [[ -n $target ]] && { overlays+=("$1"); shift; continue } ;;
    esac
    [[ -n $target ]] && { print "${${DUSK_ZH:+一次只能看一张图或一个文件夹}:-one image or folder at a time}: $target, $1"; return 1 }
    target=$1; shift
  done
  local host="" tpath=$target
  if [[ ! -e $target && $target == *:* && ${target%%:*} != */* ]]; then
    host=${target%%:*}; tpath=${target#*:}; [[ -z $tpath ]] && tpath=.
  fi
  # overlays are on the same machine as the image: drop "host:" in front, make local ones absolute
  local ovargs=""
  for a in $overlays; do
    [[ -n $host && $a == $host:* ]] && a=${a#$host:}
    if [[ -z $host ]]; then
      [[ -f $a ]] || { print "${${DUSK_ZH:+没有这个 GeoJSON 文件}:-no such GeoJSON file}: $a"; return 1 }
      a=${a:A}
    fi
    ovargs+=" --overlay ${(qq)a}"
  done
  if [[ -n $outlines ]]; then                          # where annotations live (on the image's machine)
    if [[ -n $host ]]; then outlines=${outlines#$host:}; else outlines=${outlines:a}; fi
    ovargs+=" --outlines ${(qq)outlines}"
  fi
  [[ -n $classes ]] && ovargs+=" --classes ${(qq)classes}"
  if [[ -z $host && -n $SSH_CONNECTION ]]; then      # on a server: the browser lives on your Mac
    print "${${DUSK_ZH:+这里是服务器，浏览器在你的电脑上。在你的电脑上运行：}:-This is a server — the browser is on your computer. Run this there:}"
    _dk_pink "  peek ${HOST%%.*}:${tpath:A}"
    _dk_dim  "  ${${DUSK_ZH:+（换成你 ~/.ssh/config 里这台服务器的名字）}:-(use the name this server has in your ~/.ssh/config)}"
    return 0
  fi
  [[ -n $host || -e $tpath ]] || { print "${${DUSK_ZH:+没有这个文件或文件夹}:-no such file or folder}: $tpath"; return 1 }

  setopt local_options local_traps no_monitor no_notify
  local attempt log err pid state port wfd fifo
  # closing the terminal tab (HUP) or killing the shell must not leave the ssh tunnel behind
  trap '[[ -n $pid ]] && kill $pid 2>/dev/null; exit 129' HUP   # (closing the input pipe also stops it)
  trap '[[ -n $pid ]] && kill $pid 2>/dev/null; exit 143' TERM
  for attempt in 1 2; do
    _dk_free_port || { print "${${DUSK_ZH:+找不到空闲端口}:-no free port found}"; return 1 }; port=$REPLY
    log=$(mktemp) err=$(mktemp)
    if [[ -n $host ]]; then
      _dk_view_pick_py
      # The viewer is too long for a command line (Linux allows 128 KB per argument), so the
      # server's shell reads two lines from ssh's input: a shell command, then the program
      # (base64). The viewer watches that input and exits when it closes (Ctrl-C, closed tab,
      # lost connection).
      local boot='import sys,os,base64,threading as t;c=sys.stdin.readline();t.Thread(target=lambda:(sys.stdin.read(),os._exit(0)),daemon=True).start();exec(compile(base64.b64decode(c),"dusk_view","exec"))'
      local line="DVP=${(qq)DUSK_VIEW_PYTHON}; $REPLY; exec \"\$PY\" -u -c ${(qq)boot} --port $port --brand 'Dusk View' --path ${(qq)tpath}$ovargs"
      fifo=$(mktemp -u "${TMPDIR:-/tmp}/dusk-peek.XXXXXX") && mkfifo -m 600 $fifo || return 1
      command ssh -T -o ServerAliveInterval=30 -o LogLevel=ERROR -L $port:127.0.0.1:$port "$host" "exec sh -c 'read -r l; eval \"\$l\"'" <$fifo >$log 2>$err &
      pid=$!
      exec {wfd}>$fifo; command rm -f $fifo            # kept open while peek runs
      { print -r -- $line; base64 < $script | tr -d '\n'; print } >&$wfd 2>/dev/null &!
    else
      eval "${(q)${DUSK_VIEW_PYTHON:-python3}} -u ${(q)script} --port $port --brand 'Dusk View' --path ${(q)tpath}$ovargs" >$log 2>$err &
      pid=$!
    fi
    local frames='⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏' i=0; state=""
    while (( i < 600 )); do                          # up to ~60 s (first ssh + loading a big image)
      state=$(tr -d '\r' < $log 2>/dev/null | grep -m1 -oE '^DUSK_VIEW_(READY|MISSING|ERROR).*')
      [[ -n $state ]] && break
      kill -0 $pid 2>/dev/null || break
      printf "\r  \e[38;2;228;139;180m%s\e[0m ${${DUSK_ZH:+正在 %s 上启动看图服务…}:-starting the viewer on %s…}" "${frames:$(( i++ % 10 )):1}" "${host:-${${DUSK_ZH:+本机}:-this computer}}"
      sleep 0.1
    done
    printf '\r\e[K'
    if [[ $state == DUSK_VIEW_ERROR*port* && $attempt == 1 ]]; then
      kill $pid 2>/dev/null; [[ -n $wfd ]] && { exec {wfd}>&-; wfd=""; }; command rm -f $log $err; continue
    fi
    break
  done

  {
    case $state in
      DUSK_VIEW_READY*)
        local url="http://localhost:$port/"
        _dk_pink "  ✓ ${${DUSK_ZH:+正在浏览}:-Viewing} ${host:+$host:}$tpath"
        print "    $url"
        grep -q DUSK_VIEW_NO_OPENSLIDE $log && \
          _dk_dim "    ${${DUSK_ZH:+（没有 openslide/tifffile：普通图片能看，切片需要先 peek --setup}:-(no openslide/tifffile there: PNG/JPEG work; slides need peek --setup} $host)"
        _dk_dim "    ${${DUSK_ZH:+滚轮缩放 · 拖动平移 · ←/→ 上一张/下一张 · Esc 回文件夹 · ⌘+点击开新标签页 · 这里按 Ctrl-C 结束}:-scroll to zoom · drag to pan · ←/→ next image · Esc back · ⌘-click opens a new tab · Ctrl-C here to stop}"
        _dk_dim "    ${${DUSK_ZH:+GeoJSON：同名文件自动叠上 · 拖进网页 · ◇ 或 o 打开叠加层面板}:-GeoJSON: named like the image → loads by itself · drop one onto the page · ◇ or o for the overlay panel}"
        (( ${DUSK_VIEW_NO_OPEN:-0} )) || { (( $+commands[open] )) && open "$url" }
        wait $pid ;;
      DUSK_VIEW_MISSING*)
        print "  ${${DUSK_ZH:+缺少 Python 包}:-missing Python packages}: ${state#DUSK_VIEW_MISSING }"
        if _dk_ask "  ${${DUSK_ZH:+现在装上吗？（pip --user，只装在你的用户目录）}:-Install them now? (pip --user, your user folder only)}"; then
          _dk_peek_setup "$host" && _dk_peek "${args[@]}"
        fi ;;
      DUSK_VIEW_ERROR*)
        print "  ${state#DUSK_VIEW_ERROR }" ;;
      *)
        print "  ${${DUSK_ZH:+看图服务没有启动起来：}:-the viewer did not start:}"
        grep -vE 'Address already in use|cannot listen to port|Could not request local forwarding|^bind' $err | tail -n 6 | sed 's/^/    /' ;;
    esac
  } always {
    kill $pid 2>/dev/null
    [[ -n $wfd ]] && exec {wfd}>&-
    command rm -f $log $err
  }
}
_dk_bind peek _dk_peek
