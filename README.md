# RS-DSH

在 Windows 上使用**运行在服务器上的** DeepSeek Harness（DSH）。

*A Windows desktop shell for a [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness) that runs on a remote server: it forwards the server's `dsh web` to this machine and shows it in its own window — either by starting and managing that DSH (托管) or by linking to one someone else already runs (只链接). Multi-server, desktop notifications, one-click server install, and a companion DSH plugin.*

> **非官方项目。** 本项目是社区开发的第三方工具，与 DeepSeek 没有隶属或背书关系。应用图标中的鲸鱼标志及「DeepSeek」名称归 DeepSeek 所有，这里仅用于标明所连接的软件；如权利人有异议，请提 issue，我会替换。见 [NOTICE](NOTICE)。
>
> *Unofficial, community-made tool, not affiliated with or endorsed by DeepSeek. The whale logo and the DeepSeek name belong to DeepSeek and are used only to identify the software this connects to.*

> **来源**：RS-DSH 是 [yybai25/dsh-ssh-desktop](https://github.com/yybai25/dsh-ssh-desktop)（MIT）的分支，沿用了它的 Windows 桌面壳、SSH 隧道与服务器端插件；本项目由 cy2409z 继续维护，并做了品牌重命名与功能扩展。原始版权与许可见 [LICENSE](LICENSE) 与 [NOTICE](NOTICE)。

应用通过系统自带的 ssh 登录服务器，把 DSH 的界面转发到本机，在自己的窗口里显示。DSH、它的 profile、会话和工作区都留在服务器上；本机只负责显示，不运行 DSH，也不保存任何私钥。

- 可以同时连接多台服务器，在窗口里切换
- 两种连接方式：**托管**（本应用启动/复用远端 DSH）与**只链接**（连到别人已经跑着的 DSH）
- 两种登录方式：沿用 `~/.ssh/config` 的系统 ssh，或直接用用户名 + 密码
- 远端任务完成时弹出 Windows 通知，任务栏显示角标（需要配套插件，即托管模式）
- 会话顶部有「VS Code」按钮，通过 Remote-SSH 打开会话所在的目录（同上）
- 能在服务器上一键安装或升级 DSH 和配套插件，只写入你的家目录，不需要 root
- 断线或电脑睡眠唤醒后自动重连；可以选择退出应用时是否停止远端 DSH

## 两种连接方式

每台服务器在「连接设置 → 连接方式」里选一种。

| | 托管（默认） | 只链接 |
|---|---|---|
| 远端 DSH 谁在跑 | 本应用启动或复用 | 别人：systemd、终端里手起的都算 |
| 本应用会不会启停远端 | 会（可停止、重启） | **不会**，只转发端口 |
| 服务器上需要什么 | 能 ssh 登录，装了 `dsh` | 能 ssh 登录，远端 DSH 已在监听 |
| 需要额外信息 | 工作区目录、profile | 该 DSH 的**启动令牌** |
| 服务器插件 | 加载：任务通知、任务栏角标、VS Code 按钮 | 不加载：没有通知，没有 VS Code 按钮 |
| 退出应用时 | 按「退出应用时」设置（保持 / 停止） | 不适用：只断开隧道，远端照常运行 |

**只链接**只做一件事：把 `127.0.0.1:<远端端口>` 隧道到本机，然后把带令牌的地址交给窗口。它不探测远端环境、不读远端日志、不启动不停止不重启远端进程，也不会因为本应用崩溃而影响远端 —— 那个 DSH 不是本应用启动的，本应用不管它。

### 只链接的令牌从哪来

远端启动 `dsh web` 时会打印一行 URL，形如 `http://127.0.0.1:3080/?token=3f9c...`。把 `token=` 后面那串值填进「连接设置 → DSH 登录令牌」。

- 整行粘贴也可以（`dsh web: http://…/?token=…`、`?token=…` 都会自动取出值），但填完只存值本身
- 它通常在启动那个 DSH 的终端里，或 `journalctl --user -u <单元名> | grep token`、`systemctl --user status <单元名>`
- 远端 DSH 重启后令牌通常会变，需要回来更新
- 令牌只保存在本机加密存储（Windows DPAPI）里，不会出现在页面、日志或诊断导出中

## 两种登录方式

| | 系统 ssh（默认） | 用户名 + 密码 |
|---|---|---|
| 用什么认证 | 你的 `~/.ssh/config`：密钥、agent、跳板机、端口 | 用户名 + 密码（应用内直连 ssh2） |
| 主机指纹 | 交给 ssh 自己按 `known_hosts` 判断 | 首次连接弹窗确认，指纹变化单独告警 |
| 本机是否读到私钥 | 否，ssh 自己读 | 否，不需要密钥 |
| 密码存放 | — | Windows DPAPI 加密，仅本机 |

用密码登录时第一次会要求核对主机指纹：在服务器上执行 `ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub`（或 `ssh_host_rsa_key.pub`）比对，一致再继续。指纹和上次不同会作为警告显示，而不是静默接受。

## 截图

<table>
  <tr>
    <td width="50%"><img src="docs/screenshots/sessions.png" alt="连接管理：多台服务器，一键连接、断开、重启或停止远端"></td>
    <td width="50%"><img src="docs/screenshots/install.png" alt="安装与升级：安装前列出每一步要执行的命令"></td>
  </tr>
  <tr>
    <td align="center">多台服务器，状态一目了然</td>
    <td align="center">一键安装 Node.js、DSH 和配套插件，每一步先列出来再执行</td>
  </tr>
  <tr>
    <td width="50%"><img src="docs/screenshots/server.png" alt="服务器：ssh 目标、dsh 路径、Node 版本和插件状态"></td>
    <td width="50%"><img src="docs/screenshots/settings.png" alt="连接设置：ssh 别名、工作区、端口和退出策略"></td>
  </tr>
  <tr>
    <td align="center">连接前自动探测服务器环境和插件状态（托管模式）</td>
    <td align="center">每台服务器单独设置，身份和跳板机交给 ~/.ssh/config</td>
  </tr>
</table>

*截图中的服务器名和地址均为示例。*

## 安装

运行 `RS-DSH-Setup-<版本>.exe`。默认只为当前用户安装，不需要管理员权限，也可以在安装时更改安装位置。

安装包**没有数字签名**，第一次运行时 Windows SmartScreen 可能提示「Windows 已保护你的电脑」。点「更多信息」，再点「仍要运行」即可。

## 准备

1. **ssh 能免密登录服务器。** 应用用的是 Windows 自带的 OpenSSH（`C:\Windows\System32\OpenSSH\ssh.exe`），读取你的 `%USERPROFILE%\.ssh\config`。建议在里面为服务器写一个 Host 别名，身份文件、端口、跳板机也都写在那里。先在终端里确认 `ssh <别名>` 能直接登录，不用输入密码或确认主机指纹。（用「用户名 + 密码」登录时可以跳过这一步。）
2. **服务器上有 DSH（托管模式）。** 如果还没有，添加服务器后在「连接管理 → 安装与升级」里检查一下，按提示一键安装：Node.js、pnpm、DSH 和配套插件 dsh-desktop-link 会装进 `~/.local/opt` 和 `~/.dsh`。
3. **只链接模式**还需要有人在服务器上把 DSH 跑起来，并拿到它的启动令牌，见 [只链接的令牌从哪来](#只链接的令牌从哪来)。

## 使用

1. 打开应用，在「应用 → 连接管理 → 添加服务器」里填：ssh 别名（或主机地址）、登录方式、连接方式，以及这种方式需要的字段，然后保存。
2. 点「连接」。托管模式下第一次启动远端 DSH 通常要 1–3 分钟（远端把启动链接写进日志前有缓冲），之后再连接会直接复用，只需几秒；只链接模式只是建隧道，通常一两秒。
3. 连接后，窗口里的操作和在浏览器里用 DSH 完全一样。窗口左上角的「应用」菜单可以切换服务器、打开连接管理、重新连接、测试通知。
4. 点窗口右上角的 × 不会退出，只会收起到任务栏右下角的通知区域（托盘）：连接照常保持，任务完成照常通知。单击托盘图标可以重新打开窗口；要真正退出，在托盘图标的右键菜单或「应用」菜单里选「退出」。

## 端口

DSH 的登录 cookie 绑定请求的 authority（主机 + 端口），所以应用**默认让本机端口等于远端端口**（常见是 3080），隧道是 `本机 127.0.0.1:3080 → 服务器 127.0.0.1:3080`。

由此带来一个限制：**同一时间只能有一台服务器占用同一个本机端口**。两台服务器都在 3080 上跑 DSH 时，只能先连一台、断开后再连另一台。托管模式可以在「连接设置」里改本机端口，但改了之后要自己保证 DSH 看到的 authority 仍然对得上（一般不建议）；只链接模式使用与远端相同的端口。

## 退出应用时

托管模式下，在每台服务器的「连接设置」里选择：

- **保持远端运行**（默认）：服务器上的 DSH 继续运行，下次打开应用直接接上，正在跑的任务不受影响。
- **停止远端**：正常退出时停止服务器上的 DSH。如果应用被强制结束、崩溃或长时间断网，远端会在约 10 分钟后自行停止。这需要服务器上装有配套插件。

只链接模式没有这个选项：本应用不会停止一个不是它启动的 DSH。

## 数据与日志

| 内容 | 位置 |
|---|---|
| 服务器列表 | `%APPDATA%\RS-DSH\connections.json` |
| 密码与令牌（DPAPI 加密） | `%APPDATA%\RS-DSH\secrets.json` |
| 已接受的主机指纹 | `%APPDATA%\RS-DSH\hostkeys.json` |
| 各服务器的登录状态（cookie） | `%APPDATA%\RS-DSH\Partitions\` |
| 日志 | `%APPDATA%\RS-DSH\logs\main.log`（超过 1 MB 轮换为 `main.old.log`） |

所有目录都叫 RS-DSH：默认安装位置是 `%LOCALAPPDATA%\Programs\RS-DSH`，安装程序自己的副本放在 `%LOCALAPPDATA%\RS-DSH\updater`。旧版本用过的 `%APPDATA%\DSH SSH Desktop` 和 `%APPDATA%\dsh-ssh-desktop` 不再使用，也不会被自动迁移。

密码和令牌不会写进 `connections.json`、日志或诊断导出。日志和「连接管理 → 导出诊断」生成的文件都会去掉启动令牌和连接密钥，可以直接附在问题报告里。卸载时这些数据会保留；如果不再需要，删除 `%APPDATA%\RS-DSH` 即可。

## 排障

- **只链接连上了，但窗口空白或提示登录失败**：先确认服务器上的 DSH 真的在监听那个端口（`ss -ltn | grep 3080`）；再确认令牌是当前这次启动打印的那个（DSH 重启后会变）。另外，只链接模式下「已就绪」只代表隧道建好了，不代表远端进程还在。
- **反复要求确认主机指纹**：说明上次的信任没有保存成功，检查 `%APPDATA%\RS-DSH\hostkeys.json` 是否可写；指纹变化则按弹窗提示核对服务器。
- **「停止远端」提示端口仍在监听**：服务器上既没有 `fuser` 也没有 `lsof` 时，应用只能按 pid/单元名停，剩下的需要手动 `kill`。
- **找不到窗口**：它被收起到托盘了，单击托盘图标即可。
- **连接被拒绝、认证失败**：先在终端里 `ssh <别名> echo ok` 复现一次，应用的错误信息会与 ssh 自己的一致。

## 开发

```sh
pnpm install
pnpm test                                        # 三个包的全部测试
pnpm --filter rs-dsh run package                # 生成安装包，输出到 dist/installer/
pnpm --filter rs-dsh run icon                   # 重新生成图标（assets/）
```

仓库结构：

- `packages/core`：连接引擎（ssh、远端启动、端口转发、服务器安装），纯 Node，不依赖 Electron
- `packages/desktop`：Electron 桌面端
- `packages/server-plugin`：服务器端配套插件 dsh-desktop-link（握手、租约、任务完成通知、VS Code 按钮；目前沿用上游的占位插件，后续替换为自研插件）

开发时运行 `start-desktop.cmd`；第一次使用前先运行 `setup-electron-runtime.cmd`，原因见脚本里的说明。

`pnpm install` 之后如果 `packages/desktop/node_modules/electron/dist` 是空的（Electron 的二进制没跟着落地），运行一次 `pnpm rebuild electron` 补齐。

`packages/desktop/test/smoke.js` 需要一个能正常启动的 Electron；在带完整性标签的工作区里 Electron 会起不来，这个测试文件因此失败，与产品代码无关（见 `setup-electron-runtime.cmd` 里的说明）。

## 来源与许可

本项目 fork 自 [yybai25/dsh-ssh-desktop](https://github.com/yybai25/dsh-ssh-desktop)（MIT）：

- 原始代码：Copyright (c) 2026 yybai25，见 [LICENSE](LICENSE)
- 本项目（RS-DSH）的修改：Copyright (c) 2026 cy2409z
- 鲸鱼图标与「DeepSeek」名称不在 MIT 许可范围内，见 [NOTICE](NOTICE)
- 随安装包分发的第三方组件（Electron / Chromium、ssh2 等）按其自身许可证分发，见 [NOTICE](NOTICE)

`packages/server-plugin`（`dsh-desktop-link`）目前沿用上游的占位插件，后续会替换为自研插件；「只链接」模式不加载它。
