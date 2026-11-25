# AgileX Piper H

MoveIt configuration and mock-hardware bringup of the AgileX **Piper H** arm with its gripper,
for ROS 2 Jazzy. The description comes from [`agx_arm_urdf`](https://github.com/ipa-may/agx_arm_urdf)
(`piper_h/urdf/piper_h_with_gripper_description.xacro`, no prefix, fixed to `world`).

## Packages

| Package | Purpose |
| --- | --- |
| `agx_piper_h_moveit_config` | MoveIt config: group `arm` (chain `base_link` → `gripper_tcp`, KDL) and `gripper` (prismatic joint `gripper`, fingers mimic it), poses `home`, `UP`, `REST`, `open`, `closed`, end effector `gripper_eef`, mock ros2_control with two trajectory controllers. Groups and poses from `curtmini_piper_h_gripper_moveit_config`; collision matrix computed with the Setup Assistant `collisions_updater`. |
| `agx_piper_h_bringup` | Mock hardware bringup without MoveIt: `robot_state_publisher`, `ros2_control_node`, `joint_state_broadcaster`, `arm_controller`, `gripper_controller` (`bringup.launch.py`). |

Only mock hardware is supported (no Piper driver).

## Build

```bash
vcs import src < src/agx_piper_h/dependencies.repos
rosdep install --from-paths src --ignore-src -y
colcon build --symlink-install --packages-up-to agx_piper_h_bringup agx_piper_h_moveit_config
source install/setup.bash
```

## Run

```bash
# MoveIt demo: mock hardware + move_group + RViz
ros2 launch agx_piper_h_moveit_config demo.launch.py

# Or the robot side only, with move_group separately
ros2 launch agx_piper_h_bringup bringup.launch.py
ros2 launch agx_piper_h_moveit_config move_group.launch.py
ros2 launch agx_piper_h_moveit_config moveit_rviz.launch.py
```

## Docker

```bash
cd docker
docker compose up agx_piper_h_mock                                     # bringup, no MoveIt
docker compose --profile descriptions build agx_piper_h_descriptions   # data-only image for move_group_server
# in move_group_server/
ROBOT_DESCRIPTIONS_IMAGE=agx_piper_h_descriptions:jazzy docker compose --profile rviz up
```

`docker/robot.env`, installed as `/opt/robot_descriptions/robot.env` in the descriptions image, tells
other containers how to load the robot (URDF, SRDF, MoveIt config package).

## Notes

- `pilz_cartesian_limits.yaml` is lower than the curtmini values: with joint accelerations of
  1.0 rad/s², higher Cartesian accelerations violate the joint limits along Pilz LIN motions.
- The controllers accept a residual velocity at the end of a trajectory
  (`allow_nonzero_velocity_at_trajectory_end: true`, Setup Assistant default).
