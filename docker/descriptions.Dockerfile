# syntax=docker/dockerfile:1
# Data-only image with the Piper H description (URDF, meshes), the MoveIt config (SRDF and MoveIt
# files) and the description packages they depend on, as one ament prefix in /opt/robot_descriptions.
# Other containers mount it read-only (docker image mount), e.g. move_group_server, so they need no
# rebuild to switch robots. The image cannot run: it contains nothing else.
FROM osrf/ros:jazzy-desktop AS build

SHELL ["/bin/bash", "-o", "pipefail", "-c"]
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    python3-colcon-common-extensions \
    python3-vcstool \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /ros2_ws

# Import the robot description (agx_arm_urdf)
COPY dependencies.repos /ros2_ws/src/agx_piper_h/dependencies.repos
RUN vcs import /ros2_ws/src < /ros2_ws/src/agx_piper_h/dependencies.repos

# System dependencies of the description (the MoveIt config is only needed for its files, so its
# dependencies are not installed)
RUN apt-get update && rosdep update --rosdistro jazzy \
    && rosdep install -y --rosdistro jazzy --ignore-src --from-paths src/agx_arm_urdf \
    && rm -rf /var/lib/apt/lists/*

COPY . /ros2_ws/src/agx_piper_h

ARG PREFIX=/opt/robot_descriptions

RUN source /opt/ros/jazzy/setup.bash \
    && colcon build --merge-install --install-base "${PREFIX}" \
       --packages-up-to agx_arm_urdf agx_piper_h_moveit_config \
       --cmake-args -DBUILD_TESTING=OFF

# Add the apt-installed packages the description declares to the same prefix: their share directory
# and ament index entry, no libraries. Containers mounting the image append the prefix to
# AMENT_PREFIX_PATH, so their own packages take precedence.
RUN index=share/ament_index/resource_index/packages \
    && for key in $(rosdep keys --ignore-src --from-paths src/agx_arm_urdf); do \
         if [[ -f "/opt/ros/jazzy/${index}/${key}" && -d "/opt/ros/jazzy/share/${key}" ]]; then \
           cp -a "/opt/ros/jazzy/share/${key}" "${PREFIX}/share/" \
           && cp "/opt/ros/jazzy/${index}/${key}" "${PREFIX}/${index}/"; \
         fi; \
       done

# How to load the robot from this image (URDF, SRDF, MoveIt config)
COPY docker/robot.env ${PREFIX}/robot.env

FROM scratch
ARG PREFIX=/opt/robot_descriptions
COPY --from=build ${PREFIX} ${PREFIX}
