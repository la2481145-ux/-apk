#!/usr/bin/env bash
set -euo pipefail

package_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
site_source="$package_dir/qishui-site"
site_root=/var/www/qishui-site
site_config=/etc/nginx/sites-available/qishui-site
enabled_config=/etc/nginx/sites-enabled/qishui-site

test -f "$site_source/index.html"
test -f "$site_source/files/qishui-auto.apk"
read -r -p '输入已在阿里云备案接入并完成解析的域名（如 download.example.com）: ' domain
if [[ ! "$domain" =~ ^([a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?\.)+[a-zA-Z][a-zA-Z0-9-]*$ ]]; then
  printf '%s\n' '请输入域名本身，例如 download.example.com。' >&2
  exit 1
fi
domain=${domain,,}
read -r -p '输入工信部下发、需要显示在网页底部的 ICP 备案号: ' filing_number
if [[ -z "${filing_number//[[:space:]]/}" ]]; then
  printf '%s\n' '请填写 ICP 备案号。' >&2
  exit 1
fi

staging_dir=$(mktemp -d)
trap 'rm -f -- "$staging_dir/index.html" "$staging_dir/nginx.conf"; rmdir -- "$staging_dir"' EXIT
python3 - "$site_source/index.html" "$staging_dir/index.html" "$filing_number" <<'PYTHON'
import html
import sys
from pathlib import Path

source, output = (Path(value) for value in sys.argv[1:3])
filing_number = html.escape(sys.argv[3])
page = source.read_text(encoding="utf-8")
footer = f'<footer><a href="https://beian.miit.gov.cn/">{filing_number}</a></footer>'
output.write_text(page.replace('<!-- ICP_FOOTER -->', footer), encoding="utf-8")
PYTHON

cat > "$staging_dir/nginx.conf" <<NGINX
server {
    listen 80;
    server_name $domain;
    root $site_root;
    index index.html;

    location = /files/qishui-auto.apk {
        default_type application/vnd.android.package-archive;
        add_header Content-Disposition 'attachment; filename="qishui-auto.apk"';
    }
}
NGINX

sudo -v
if sudo test -e "$site_config" && ! sudo grep -Fq "server_name $domain;" "$site_config"; then
  printf '%s\n' "已有汽水自动连播站点配置，请检查 $site_config。" >&2
  exit 1
fi

sudo apt-get update
sudo apt-get install -y nginx certbot python3-certbot-nginx
sudo install -d -m 0755 "$site_root/files"
sudo install -m 0644 -- "$site_source/files/"* "$site_root/files/"
sudo install -m 0644 -- "$staging_dir/index.html" "$site_root/index.html"
if ! sudo test -e "$site_config"; then
  sudo install -m 0644 -- "$staging_dir/nginx.conf" "$site_config"
fi
if ! sudo test -e "$enabled_config"; then
  sudo ln -s -- "$site_config" "$enabled_config"
fi
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx
sudo certbot --nginx --redirect --keep-until-expiring -d "$domain"
printf '\n网站地址 https://%s/\n' "$domain"
