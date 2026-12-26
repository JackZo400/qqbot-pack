#!/usr/bin/env bash
# 只在临时目录中测试配置生成。Docker、磁盘和内存检查使用替身。
set -euo pipefail
installer="$(cd "$(dirname "$0")" && pwd)/install.sh"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp" PATH="$tmp:$PATH"
unset QQBOT_DIR QQBOT_ACCOUNT QQBOT_WS_PORT QQBOT_UI_PORT QQBOT_IMAGE
cat > "$tmp/docker" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$HOME/calls"
[[ "$*" == "compose version" ]]
STUB
printf '%s\n' '#!/bin/sh' 'printf "disk\nfake 9000 10 8990\n"' > "$tmp/df"
printf '%s\n' '#!/bin/sh' 'echo x86_64' > "$tmp/uname"
chmod +x "$tmp"/{df,docker,uname}
# 使用 Bash 函数覆盖外部 awk 的内存查询，保留 df 解析逻辑。
awk() {
  if [[ "$1" == *MemTotal* ]]; then echo 4096; else command awk "$@"; fi
}
export -f awk
reject() {
  if bash "$installer" --dry-run "$@" > /dev/null 2>&1; then
    echo "错误接受了参数 $*" >&2
    exit 1
  fi
}
reject --dir
reject --account abc
reject --ws-port 0
reject --ws-port 03001 --ui-port 3001
reject --ui-port 65536
reject --dir --check
[[ ! -e "$tmp/calls" && ! -e "$HOME/qqbot" ]]
target="$tmp/test dir"
mkdir "$target"
touch "$target/keep.sh"
bash "$installer" --dry-run --dir "$target" --ws-port 03981 --ui-port 6098 --account 12345
[[ $(cat "$tmp/calls") == "compose version" && ! -x "$target/keep.sh" ]]
grep -qF '127.0.0.1:3981:3001' "$target/docker-compose.yml"
grep -qF 'ACCOUNT=12345' "$target/docker-compose.yml"
for script in "$target"/{start,stop,qr,logs}.sh; do
  [[ -x "$script" ]]
  bash -n "$script"
done
