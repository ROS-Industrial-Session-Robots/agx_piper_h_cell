# syntax=docker/dockerfile:1
# Piper H bringup: robot_state_publisher, ros2_control (mock hardware) and controllers. No MoveIt.
FROM ros:jazzy-ros-base

SHELL ["/bin/bash", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    python3-colcon-common-extensions \
    python3-vcstool \
    ros-jazzy-rmw-cyclonedds-cpp \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws

# Import the robot description (agx_arm_urdf)
COPY dependencies.repos /ros2_ws/src/agx_piper_h/dependencies.repos
RUN vcs import /ros2_ws/src < /ros2_ws/src/agx_piper_h/dependencies.repos

# System dependencies of the description and the bringup. The MoveIt config is only needed for its
# config files (controlled URDF, ros2_controllers.yaml), so its MoveIt dependencies are not installed.
COPY agx_piper_h_bringup/package.xml /ros2_ws/src/agx_piper_h/agx_piper_h_bringup/
RUN apt-get update && rosdep update --rosdistro jazzy \
    && rosdep install -y --rosdistro jazzy --ignore-src \
       --from-paths src/agx_arm_urdf src/agx_piper_h/agx_piper_h_bringup \
       --skip-keys "agx_piper_h_moveit_config" \
    && rm -rf /var/lib/apt/lists/*

COPY . /ros2_ws/src/agx_piper_h

RUN source /opt/ros/jazzy/setup.bash && \
    colcon build --symlink-install --packages-up-to agx_piper_h_bringup \
      --cmake-args -DBUILD_TESTING=OFF

COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
CMD ["ros2", "launch", "agx_piper_h_bringup", "bringup.launch.py"]
