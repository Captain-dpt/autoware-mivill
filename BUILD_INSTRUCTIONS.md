# Autoware 构建说明

## 当前构建问题

构建过程中遇到了以下缺失的依赖包：

1. **`libgeographic-dev`** - `eagleye_coordinate` 包需要
2. **`liblttng-ust-dev`** - `agnocastlib` 包需要
3. **`libopencv-contrib-dev`** - `yabloc_image_processing` 包需要（包含 ximgproc 模块）
   - **注意**：在 Jetson 平台上，NVIDIA 的 `libopencv-dev` 4.8.0 与 Ubuntu 的 `libopencv-contrib-dev` 4.5.4 冲突
   - **解决方案**：使用提供的脚本手动安装 ximgproc 头文件（见下方）

## 快速解决方案

### 方法 1: 直接安装所有缺失的依赖（推荐）

**对于 Jetson 平台（NVIDIA OpenCV）：**

```bash
# 安装其他依赖
sudo apt-get update
sudo apt-get install -y libgeographic-dev geographiclib-tools liblttng-ust-dev
sudo geographiclib-get-geoids egm2008-1

# 手动安装 OpenCV ximgproc 头文件（避免包冲突）
cd /home/nvidia/autoware
./install_opencv_ximgproc.sh
```

**对于标准 Ubuntu 系统：**

```bash
sudo apt-get update
sudo apt-get install -y libgeographic-dev geographiclib-tools liblttng-ust-dev libopencv-contrib-dev
sudo geographiclib-get-geoids egm2008-1
```

### 方法 2: 使用 rosdep 安装

```bash
cd /home/nvidia/autoware
source /opt/ros/humble/setup.bash
rosdep install -y --from-paths src --ignore-src --rosdistro $ROS_DISTRO
```

注意：如果 rosdep 仍然报错，可以手动安装：

```bash
sudo apt-get install -y libgeographic-dev
```

### 2. 安装 geoid 数据（可选但推荐）

```bash
sudo geographiclib-get-geoids egm2008-1
```

### 3. 继续构建

```bash
cd /home/nvidia/autoware
source /opt/ros/humble/setup.bash
colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=Release
```

## 完整的构建流程

如果您还没有安装所有依赖，可以运行：

```bash
# 1. 安装 rosdep 依赖
cd /home/nvidia/autoware
source /opt/ros/humble/setup.bash
./rosdep_install.sh

# 2. 安装所有缺失的系统依赖
sudo apt-get install -y libgeographic-dev geographiclib-tools liblttng-ust-dev libopencv-contrib-dev
sudo geographiclib-get-geoids egm2008-1

# 3. 构建工作空间
colcon build --symlink-install --cmake-args -DCMAKE_BUILD_TYPE=Release
```

## 如果使用 setup-dev-env.sh

Autoware 提供了自动化安装脚本：

```bash
cd /home/nvidia/autoware
./setup-dev-env.sh -y --module all --ros-distro humble
```

这会自动安装所有必要的依赖，包括 `libgeographic-dev`。
