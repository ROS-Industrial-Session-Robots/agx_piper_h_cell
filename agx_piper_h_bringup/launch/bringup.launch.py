"""Piper H with ros2_control mock hardware: robot_state_publisher, ros2_control_node and controllers.

No MoveIt here: move_group runs in its own container (or: ros2 launch agx_piper_h_moveit_config
move_group.launch.py).
"""

from launch import LaunchDescription
from launch.substitutions import Command, FindExecutable, PathJoinSubstitution
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue
from launch_ros.substitutions import FindPackageShare


def generate_launch_description() -> LaunchDescription:
    moveit_config = FindPackageShare("agx_piper_h_moveit_config")

    # Controlled URDF: description + ros2_control tags (mock_components/GenericSystem)
    robot_description = ParameterValue(
        Command(
            [
                FindExecutable(name="xacro"),
                " ",
                PathJoinSubstitution([moveit_config, "config", "agx_piper_h.urdf.xacro"]),
            ]
        ),
        value_type=str,
    )

    return LaunchDescription(
        [
            Node(
                package="robot_state_publisher",
                executable="robot_state_publisher",
                output="screen",
                parameters=[{"robot_description": robot_description}],
            ),
            Node(
                package="controller_manager",
                executable="ros2_control_node",
                output="screen",
                parameters=[PathJoinSubstitution([moveit_config, "config", "ros2_controllers.yaml"])],
                # The controller manager reads the URDF from the topic of robot_state_publisher
                remappings=[("/controller_manager/robot_description", "/robot_description")],
            ),
            Node(
                package="controller_manager",
                executable="spawner",
                output="screen",
                arguments=["joint_state_broadcaster", "arm_controller", "gripper_controller"],
            ),
        ]
    )
