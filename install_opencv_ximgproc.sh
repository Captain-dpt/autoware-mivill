#!/bin/bash
# 脚本：手动安装 OpenCV ximgproc 头文件（避免包冲突）
# 适用于 Jetson 平台，NVIDIA OpenCV 4.8.0 与 Ubuntu libopencv-contrib-dev 冲突的情况

set -e

echo "正在安装 OpenCV ximgproc 头文件..."
echo ""

# 检查是否已下载 deb 包
DEB_FILE="/tmp/libopencv-contrib-dev_*.deb"
if ! ls $DEB_FILE 1> /dev/null 2>&1; then
    echo "下载 libopencv-contrib-dev 包..."
    cd /tmp
    apt download libopencv-contrib-dev
fi

# 提取 deb 包
EXTRACT_DIR="/tmp/opencv-contrib-extract"
if [ ! -d "$EXTRACT_DIR/usr/include/opencv4/opencv2/ximgproc" ]; then
    echo "提取 deb 包内容..."
    cd /tmp
    rm -rf "$EXTRACT_DIR"
    mkdir -p "$EXTRACT_DIR"
    dpkg-deb -x libopencv-contrib-dev_*.deb "$EXTRACT_DIR"
fi

# 复制 ximgproc 头文件
XIMGPROC_SRC="$EXTRACT_DIR/usr/include/opencv4/opencv2/ximgproc"
XIMGPROC_DST="/usr/include/opencv4/opencv2/ximgproc"

if [ -d "$XIMGPROC_SRC" ]; then
    echo "复制 ximgproc 头文件到 $XIMGPROC_DST"
    sudo cp -r "$XIMGPROC_SRC" "$XIMGPROC_DST"
    echo "ximgproc 头文件安装完成！"
    echo ""
    echo "验证安装："
    ls -la "$XIMGPROC_DST/segmentation.hpp" && echo "✓ segmentation.hpp 已安装"
else
    echo "错误：未找到 ximgproc 头文件"
    exit 1
fi

# 清理临时文件（可选）
read -p "是否清理临时文件？(y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$EXTRACT_DIR"
    rm -f /tmp/libopencv-contrib-dev_*.deb
    echo "临时文件已清理"
fi

echo ""
echo "安装完成！现在可以重新构建 yabloc_image_processing 包了。"
