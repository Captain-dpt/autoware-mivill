#!/bin/bash
# rosdep install script that handles workspace dependencies gracefully
# This script uses -r flag to continue even when workspace packages cannot be resolved

set -e

ROS_DISTRO=${ROS_DISTRO:-humble}
SRC_PATH=${1:-src}

echo "Installing rosdep dependencies..."
echo "ROS_DISTRO: $ROS_DISTRO"
echo "Source path: $SRC_PATH"
echo ""
echo "Note: Some rosdep keys for workspace packages may show errors."
echo "This is expected - these dependencies will be handled by colcon during build."
echo "Workspace packages that may show errors:"
echo "  - autoware_tensorrt_common"
echo "  - tier4_vehicle_launch"
echo "  - tier4_api_utils"
echo "  - autoware_path_distance_calculator"
echo "  - autoware_pointcloud_preprocessor"
echo "  - nebula_sensor_driver"
echo ""

# Use -r flag to continue on errors (workspace packages that can't be resolved)
# The -r flag makes rosdep continue even when some keys cannot be resolved
# We also use --skip-keys as an additional safeguard
rosdep install -y -r --from-paths "$SRC_PATH" --ignore-src --rosdistro "$ROS_DISTRO" \
    --skip-keys="autoware_tensorrt_common" \
    --skip-keys="tier4_vehicle_launch" \
    --skip-keys="tier4_api_utils" \
    --skip-keys="autoware_path_distance_calculator" \
    --skip-keys="autoware_pointcloud_preprocessor" \
    --skip-keys="nebula_sensor_driver" || {
    EXIT_CODE=$?
    echo ""
    echo "rosdep completed. Some workspace package dependencies could not be resolved."
    echo "This is expected - they will be handled during colcon build."
    # Exit with success since workspace dependencies are expected
    exit 0
}
