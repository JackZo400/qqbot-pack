# 爱绫 QQbot 一键包

[安装脚本](install.sh) 负责生成 Docker Compose 配置并启动 QQ 机器人后端。
协议端用 NapCat（跑官方 Linux QQ + 注入），出口是 OneBot v11，扫码登录，容器化。

**不做什么**：不做人格、不做插件、不造协议。上层（Koishi / NoneBot / 自己的代码）接 OneBot 就行。

## 先检查，再启动

在仓库根目录执行。先读[环境要求](#硬要求)，再按需选择步骤。使用空的专用目录，已有同名脚本和配置会被覆盖。

```bash
bash install.sh --help
bash install.sh --check
bash install.sh --dry-run --dir "$HOME/qqbot"
```

`--check` 只执行环境检查。`--dry-run` 仍要求 Docker 和 Compose 可用，会写入配置及管理脚本，但不会拉取镜像或启动容器。二者分开运行。

确认目录和配置后再启动。以下命令会下载镜像并创建容器：

```bash
bash install.sh --dir "$HOME/qqbot"
```

默认将 OneBot 和管理页面绑定到本机回环地址。上层可用 [dsh-onebot](https://github.com/JackZo400/dsh-onebot) 等客户端连接。扫码链接、令牌和登录数据只在自己控制的设备上处理。

可选参数：

| 参数 | 默认 | 说明 |
|---|---|---|
| `--dir` | `~/qqbot` | 装到哪 |
| `--account` | 空 | QQ 号；留空也能起，登录时扫码 |
| `--ws-port` | 3001 | OneBot WS 端口 |
| `--ui-port` | 6099 | WebUI 端口 |
| `--check` | — | 只检查环境，不动手 |
| `--dry-run` | — | 只生成配置，不拉镜像不起容器 |

装完：

    cd ~/qqbot
    ./qr.sh      # 看二维码，手机 QQ 扫
    ./logs.sh    # 全部日志
    ./stop.sh    # 停

## 硬要求

- **x86_64**（arm 得另做，别硬装）
- **内存 ≥ 2GB**，1G 的机器 QQ 起不来
- **磁盘 ≥ 6GB**（镜像约 2.1GB，装开更大）
- docker + docker compose 插件
- 端口 3001 / 6099 空闲（脚本会查）

## 历史验证范围

在 NAS 上真跑通过一次（2026-11-17 19:33）：

- 环境检查、端口冲突检测 ✅
- `docker compose config` 语法 ✅
- 容器起来，QQ 客户端加载完成（`[preload] succeeded`）✅
- **二维码正常输出**：字符画 + `/app/napcat/cache/qrcode.png` + 一行 `https://txz.qq.com/p?k=...` 解码地址 ✅

**没验的**：真正扫码登录后的收发（那要用真 QQ 号登一次，不敢拿现有账号试）。
所以本文档不说「装完就能用」——**登录那一步得你自己扫**。

## 已知坑

- 如果终端二维码变形，请直接查看容器里的 `/app/napcat/cache/qrcode.png`。不要把二维码、登录链接或原始日志提交给第三方网站。
- 免费 VPS 很多给的是 1G，装之前先看 `free -m`
- 容器里没有 dbus，日志会刷一堆 `Failed to connect to the bus`——旧测试中该提示未影响二维码显示，登录结果需另行确认
- 默认数据目录是 `~/qqbot/data/`。更换安装目录后请相应调整路径，备份时注意保护登录状态。

## License

[MIT](LICENSE) © 2026 JackZo400。适用于本仓库的安装脚本与文档；下载的 NapCat、Linux QQ 及第三方 Docker 镜像仍遵循各自上游的许可与使用条款。
