# Gitea 双源备份

本仓库通过 GitHub Actions 自动把 GitHub 上的完整 Git 引用镜像到 Gitea，包括分支、标签和提交历史。GitHub 仍是主开发源；Gitea 作为备用源，用于下载页容灾、代码备份和安装包备用地址。

## 工作流

工作流文件：

```text
.github/workflows/gitea-mirror.yml
```

触发方式：

- 任意 GitHub push 后自动执行
- 可在 GitHub Actions 页面手动执行 `Mirror to Gitea`

工作流使用 `git push --mirror`，让 Gitea 仓库与 GitHub 仓库的 Git 引用保持一致。Gitea 上独立存在但 GitHub 没有的引用会被删除，因此不要把 Gitea 当作主写入源。

## 第一步：创建 Gitea 空仓库

在 Gitea 上创建一个空仓库，建议名称保持：

```text
vibelink
```

不要初始化 README、`.gitignore` 或许可证，避免产生无关初始提交。

## 第二步：创建 Gitea 访问令牌

在 Gitea 中创建访问令牌，授予该仓库的写入权限。不同 Gitea 版本的权限名称可能不同，经典令牌通常选择 `repo` 相关权限。

令牌只保存在 GitHub Secrets 中，不写入仓库文件。

## 第三步：配置 GitHub Secrets

进入 GitHub 仓库：

```text
Settings → Secrets and variables → Actions → Repository secrets
```

添加以下 Secrets：

| Secret | 必填 | 示例 | 说明 |
|---|---:|---|---|
| `GITEA_HOST` | 是 | `gitea.example.com` | Gitea 主机，可带端口；不要在末尾加 `/` |
| `GITEA_OWNER` | 是 | `ascanzen` | Gitea 仓库所属用户或组织 |
| `GITEA_USERNAME` | 是 | `ascanzen` | 用于 HTTPS 认证的 Gitea 用户名 |
| `GITEA_TOKEN` | 是 | `glpat-...` | Gitea 访问令牌，仅存 Secrets |
| `GITEA_REPO` | 否 | `vibelink` | 仓库名；不配置时默认 `vibelink` |

`GITEA_HOST` 可以写 `gitea.example.com:3000`，也可以写完整 `https://gitea.example.com`；工作流会自动去掉协议和末尾斜杠。

## 第四步：验证自动备份

1. 推送一次提交到 GitHub。
2. 打开 GitHub 仓库的 **Actions**。
3. 选择 **Mirror to Gitea**，确认工作流通过。
4. 打开 Gitea 仓库，确认分支、标签、提交和 `downloads/` 目录已同步。

也可以手动运行一次工作流，无需制造新提交。

## 手动本地备份

如果需要在本机手动镜像：

```bash
cd /Volumes/REN2025/vibelink-agent-github
git remote add gitea https://<GITEA_USERNAME>@<GITEA_HOST>/<GITEA_OWNER>/vibelink.git
git push --mirror gitea
```

执行第二条命令时输入 Gitea 令牌作为密码。不要把令牌直接拼接到远程 URL 后提交或保存。

## 下载页双源切换

Gitea 镜像完成后，DMG 的 Gitea 路径应与仓库路径一致：

```text
downloads/0.3.0-build31/VibeLink-Agent-0.3.0-build31.dmg
```

官网或 App 内下载逻辑可以按以下顺序处理：

1. 优先使用 GitHub Pages 或 GitHub Release 地址。
2. GitHub 不可达、状态码异常或下载校验失败时，切换到 Gitea 备用地址。
3. 下载完成后必须重新计算 SHA-256；只有哈希与 `latest.json` 或页面公布值一致才允许安装。
4. 若两个源的哈希不一致，停止安装并提示重新下载，不要选择任一来源强行打开。

更新安装包时，先把新 DMG 提交并推送到 GitHub；工作流会自动同步 Gitea。确认两个源都可访问且哈希一致后，再更新 App 内下载地址和官网页面。
