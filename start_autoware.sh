
source /opt/ros/humble/setup.bash
source /home/nvidia/autoware/install/setup.bash

MAP_PATH="${HOME}/autoware_map/sample-map-planning"
DATA_PATH="${HOME}/autoware_data"

ros2 launch autoware_launch planning_simulator.launch.xml \
  map_path:="${MAP_PATH}" \
  vehicle_model:=sample_vehicle \
  sensor_model:=sample_sensor_kit \
  data_path:="${DATA_PATH}"

