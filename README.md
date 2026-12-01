# VibeLink Agent GitHub Download Site

独立的 VibeLink Agent 静态下载站，可直接用于 GitHub Pages，也可整体迁移到其他静态托管。

## 当前安装包

- 版本：`0.3.0` build `31`
- 文件：`downloads/0.3.0-build31/VibeLink-Agent-0.3.0-build31.dmg`
- 大小：`12,087,570` bytes（约 11.5 MiB）
- SHA-256：`8578958ef89b4f6fdd8e4e99394bd9f029b08e3a53c8a08195b4181baeedd00a`
- 系统：macOS 14.0+，通用架构（arm64 / x86_64）
- 签名与公证：Developer ID Application `ren xingguo (3Q2YTS8A82)`；Apple 公证 Accepted，票据已装订，Gatekeeper 评估通过。

`MacAgentInstaller.json` 是从原发布目录原样复制的构建清单；其中文件名为发布时的 `VibeLink-Agent-0.3.0.dmg`。GitHub 目录为避免旧版本缓存，将实际 DMG 重命名为带 build 号的文件名，内容和 SHA-256 未改变。

## 本地预览

```bash
cd /Volumes/REN2025/vibelink-agent-github
python3 -m http.server 8080
```

浏览器打开：

- 中文：<http://127.0.0.1:8080/>
- English：<http://127.0.0.1:8080/en/>
- 日本語：<http://127.0.0.1:8080/ja/>

## 一键发布

```bash
make verify   # 校验元数据、SHA-256 和本地链接
make publish  # 校验、提交、打标签并推送到 GitHub
```

发布标签格式为 `v<version>-build<build>`，例如 `v0.3.0-build31`。

## Gitea 双源备份

GitHub push 后可通过 GitHub Actions 自动把完整仓库镜像到 Gitea，用于代码备份和安装包备用下载。Gitea 地址、用户名和令牌通过 GitHub Secrets 注入，不写入仓库。

- Gitea 仓库：<https://gitea.com/ascanzen/vibelink>
- Gitea DMG 直链：<https://gitea.com/ascanzen/vibelink/raw/branch/main/downloads/0.3.0-build31/VibeLink-Agent-0.3.0-build31.dmg>

配置步骤、Secrets 名称和下载校验规则见 [Gitea 双源备份](docs/gitea-mirror.md)。

## 发布到 GitHub Pages

```bash
cd /Volumes/REN2025/vibelink-agent-github
git init
git add .
git commit -m "Publish VibeLink Agent 0.3.0 build31 download page"
git branch -M main
git remote add origin git@github.com:<OWNER>/<REPOSITORY>.git
git push -u origin main
```

然后在 GitHub 仓库中进入 **Settings → Pages**，选择 **Deploy from a branch**，分支选择 `main`、目录选择 `/ (root)`。

如果使用 GitHub Release 分发 DMG，可给提交打标签并上传安装包：

```bash
git tag v0.3.0-build31
git push origin v0.3.0-build31
```

Release 资源上传后，把三个 HTML 页面中的 DMG 相对链接替换为 Release 资源地址；若继续使用仓库内文件，则当前相对路径可直接工作。

## 替换官网下载页

当前页面是自包含静态页，无构建步骤、无外部脚本和追踪资源。官网切换时可将以下路径映射到现有路由：

- `/zh-Hans/install` → `index.html`
- `/en/install` → `en/index.html`
- `/ja/install` → `ja/index.html`

若官网仍保留隐私政策、支持页和历史版本，应把这些页面一起迁移或在本页保留有效跳转；本目录当前只包含下载页所需内容和支持邮箱。

## 发布前注意

此 DMG 的实际构建时间是 **2026-11-23**。如果 `viberlink` 主仓库在该日期之后有需要进入安装包的 Mac、配对、权限、语音或安全变更，必须先重新构建、签名、公证、装订票据、核验 SHA-256，并完成必要真机验证，再替换本目录文件。不要仅因网页文案更新就宣称旧 DMG 已包含新代码。

更新版本时：

1. 将新 DMG 放入 `downloads/<version>-build<N>/`。
2. 复制或生成 `MacAgentInstaller.json` 与 SHA-256 文件。
3. 更新三个语言页面中的版本、日期、大小、SHA-256、签名和安装说明。
4. 更新 `latest.json`。
5. 本地检查所有相对链接和下载文件哈希。
6. 提交并推送；如使用 Release，同步上传 DMG。
