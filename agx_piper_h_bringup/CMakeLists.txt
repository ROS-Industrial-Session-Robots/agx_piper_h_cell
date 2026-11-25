cmake_minimum_required(VERSION 3.22)
project(agx_piper_h_bringup)

find_package(ament_cmake REQUIRED)

install(DIRECTORY launch DESTINATION share/${PROJECT_NAME})

ament_package()
