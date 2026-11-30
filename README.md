# 汽水自动连播 · 下载与教程

一个纯静态页面，提供安卓安装包（APK）下载、视频教程与图文设置说明，无需构建，直接打开即可使用。

## 目录结构

```
.
├── index.html            # 站点单页（下载入口 + 视频教程 + 图文教程）
├── files/
│   ├── qishui-auto.apk   # 安卓安装包（34.2 MB）
│   ├── tutorial-1.mp4    # 视频教程一（0:32）及封面 tutorial-1.jpg
│   ├── tutorial-2.mp4    # 视频教程二（1:03）及封面 tutorial-2.jpg
│   ├── settings-steps.jpg    # 设置步骤图
│   ├── settings-detail.jpg   # 详细步骤图
│   └── accessibility.jpg     # 无障碍页面截图
├── qishui-deploy.sh      # Ubuntu/Debian + Nginx 一键部署脚本
└── README.md
```

## 本地预览

在项目根目录执行：

```bash
python -m http.server 8000
```

然后访问 http://localhost:8000/。

## 部署到自建服务器

适用于已备案、域名已解析到服务器的 Ubuntu / Debian：

```bash
chmod +x qishui-deploy.sh
./qishui-deploy.sh
```

脚本会依次完成：

1. 询问域名与 ICP 备案号，把备案号写入页脚；
2. 安装 Nginx、Certbot，将站点复制到 `/var/www/qishui-site`；
3. 写入 Nginx 配置，APK 以 `application/vnd.android.package-archive` 类型下载；
4. 通过 Certbot 申请并启用 HTTPS。

## 部署到 GitHub Pages

如果只想快速上线，也可以直接用 GitHub Pages 托管（静态页面，无需构建）：

1. 仓库 **Settings → Pages**；
2. Source 选择 **Deploy from a branch**，分支选 `main`，目录选 `/ (root)`；
3. 保存后等待发布，访问 `https://<用户名>.github.io/<仓库名>/`。

注意：免费账号的 Pages 要求仓库为公开状态；仓库内单文件需小于 100 MB（本项目最大文件为 34.2 MB 的 APK）。
