# 更新日志

## 0.2.0 — 2026-12-12

首个 RS-DSH 版本，由 [DSH SSH Desktop](https://github.com/yybai25/dsh-ssh-desktop)（yybai25，MIT）更名而来。

- 项目更名 RS-DSH（Remote SSH · DeepSeek Harness），仓库迁移到 [cy2409z/RS-DSH](https://github.com/cy2409z/RS-DSH)
- 包名：`rs-dsh-workspace`、`rs-dsh`、`@rs-dsh/core`
- 产品名、可执行文件、开始菜单与快捷方式、安装包（`RS-DSH-Setup-<版本>.exe`）统一为 RS-DSH
- appId / AppUserModelID 改为 `com.cy2409z.rsdsh`（开发构建为 `com.cy2409z.rsdsh.dev`）
- 用户数据目录改为 `%APPDATA%\RS-DSH`（不做迁移：此前没有正式发布过）
- 服务器侧标识改为 `rs-dsh-<port>`：systemd 用户单元、`~/.dsh/*.log`、`*.pid`、`*.env` 与进程标记
- 服务器端插件仍是沿用上游的 `dsh-desktop-link`（占位），「只链接」模式不加载它
- 许可证保持 MIT：保留 yybai25 的版权行，追加本项目修改的版权行
- 文档：README 补齐两种连接方式（托管 / 只链接）、两种登录方式与只链接令牌的获取；NOTICE 补充第三方组件与商标说明

### 升级注意

- 此版本与旧名（DSH SSH Desktop / `dsh-ssh-desktop`）不共享数据目录和安装身份，请先卸载旧版本再安装
- 若服务器上还跑着旧版本启动的 harness：新版按 `rs-dsh-<port>` 找进程，认不出旧标记。先试「停止远端」（它会在单元/pid 之外用 `fuser`/`lsof` 按端口兜底）；服务器上没有这两个工具时，手动清理 `~/.dsh/dsh-ssh-desktop-*` 与对应的 systemd 用户单元
