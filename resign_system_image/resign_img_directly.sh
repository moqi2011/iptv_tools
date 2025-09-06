#!/bin/bash
set -e

# === 配置路径 ===
ORIG_IMG="system.img"
PATCHED_IMG="system-patched.img"
MOUNT_DIR="./mnt_system"
CERT_DIR="./certs"
SIGNAPK_JAR="./signapk.jar"

# === 0. 权限检查 ===
if [ "$EUID" -ne 0 ]; then
  echo "❌ 请使用 root 用户执行此脚本"
  exit 1
fi

# === 1. 复制原始镜像 ===
echo "📦 复制 $ORIG_IMG 为 $PATCHED_IMG"
cp "$ORIG_IMG" "$PATCHED_IMG"

# === 2. 创建挂载目录 ===
mkdir -p "$MOUNT_DIR"

# === 3. 挂载新镜像（启用写入） ===
echo "🔗 挂载 $PATCHED_IMG 到 $MOUNT_DIR"
mount -o loop,rw "$PATCHED_IMG" "$MOUNT_DIR"

# === 4. 查找并签名 APK 文件 ===
echo "🔐 查找并签名 APK..."
find "$MOUNT_DIR" -type f -name "*.apk" | while read -r apk; do
  echo "📦 签名: ${apk#$MOUNT_DIR/}"

  java -Djava.library.path=./libs -jar "$SIGNAPK_JAR" \
    "$CERT_DIR/platform.x509.pem" "$CERT_DIR/platform.pk8" \
    "$apk" "$apk.signed"

  zipalign -f 4 "$apk.signed" "$apk"
  rm -f "$apk.signed"
done

# === 5. 卸载镜像 ===
echo "🛑 卸载挂载目录"
umount "$MOUNT_DIR"
rmdir "$MOUNT_DIR"

echo "✅ 已完成！修改后的镜像位于：$PATCHED_IMG"