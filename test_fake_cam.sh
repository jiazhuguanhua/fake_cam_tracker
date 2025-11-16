#!/bin/bash
# Fake Cam Tracker 测试脚本

echo "========================================="
echo "  Fake Cam Tracker 测试"
echo "========================================="
echo ""

# 检查ROS环境
if [ -z "$ROS_DISTRO" ]; then
    echo "加载ROS环境..."
    source /opt/ros/noetic/setup.bash
    source ~/drone_uavgp_ws/devel/setup.bash
fi

echo "1. 启动 fake_cam_tracker 节点..."
echo "   请在另一个终端运行："
echo "   roslaunch fake_cam_tracker fake_cam_tracker.launch"
echo ""
read -p "节点启动后按回车继续..."

echo ""
echo "2. 测试 Ball 检测模式 (control=1)..."
rostopic pub -1 /cam_tracker/tracker_control std_msgs/UInt8 "data: 1"
sleep 1
echo "   查看输出："
rostopic echo /cam_tracker/info -n 1

echo ""
echo "3. 测试 Car 检测模式 (control=2)..."
rostopic pub -1 /cam_tracker/tracker_control std_msgs/UInt8 "data: 2"
sleep 1
echo "   查看输出："
rostopic echo /cam_tracker/info -n 1

echo ""
echo "4. 测试停止模式 (control=0)..."
rostopic pub -1 /cam_tracker/tracker_control std_msgs/UInt8 "data: 0"
echo "   节点已停止发布"

echo ""
echo "========================================="
echo "  测试完成！"
echo "========================================="
