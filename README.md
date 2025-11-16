# Fake Cam Tracker

模拟 `cam_tracker` 节点的行为，用于仿真环境中的测试。

## 功能概述

该节点模拟真实 cam_tracker 的 Subscribe-Publish 接口，发布假检测数据，适用于无法使用真实相机的仿真场景。

## 接口定义

### 订阅话题
- **话题**: `/cam_tracker/tracker_control`
- **类型**: `std_msgs/UInt8`
- **功能**: 控制检测模式
  - `0`: 停止发布
  - `1`: 开始检测ball（抓取区模式）
  - `2`: 开始检测car（释放区模式）

### 发布话题
- **话题**: `/cam_tracker/info`
- **类型**: `cam_tracker/CamTrack`
- **频率**: 可配置（默认10Hz）
- **功能**: 周期性发布检测结果

## 模拟模式

在 `config/fake_cam_config.yaml` 中配置：

### 1. Center模式（默认）
```yaml
simulation_mode: "center"
image_center_x: 320
image_center_y: 240
```
发布固定的画面中心坐标。

### 2. Offset模式
```yaml
simulation_mode: "offset"
offset_x: 20
offset_y: 20
offset_direction: "right"  # 可选: left, right, up, down, cycle
```
发布中心偏移的坐标：
- `left`: 中心向左偏移20像素
- `right`: 中心向右偏移20像素
- `up`: 中心向上偏移20像素
- `down`: 中心向下偏移20像素
- `cycle`: 循环切换（中心→右→下→左→上）

### 3. Random模式
```yaml
simulation_mode: "random"
random_range_x: 20
random_range_y: 20
```
在中心附近随机生成坐标（±20像素范围内）。

## 使用方法

### 1. 编译包
```bash
cd ~/drone_uavgp_ws
catkin_make
source devel/setup.bash
```

### 2. 启动节点
```bash
roslaunch fake_cam_tracker fake_cam_tracker.launch
```

### 3. 发送控制指令
```bash
# 开始检测ball
rostopic pub /cam_tracker/tracker_control std_msgs/UInt8 "data: 1"

# 开始检测car
rostopic pub /cam_tracker/tracker_control std_msgs/UInt8 "data: 2"

# 停止发布
rostopic pub /cam_tracker/tracker_control std_msgs/UInt8 "data: 0"
```

### 4. 查看输出
```bash
rostopic echo /cam_tracker/info
```

## 配置参数

所有参数都在 `config/fake_cam_config.yaml` 中配置：

| 参数 | 类型 | 默认值 | 说明 |
|------|------|--------|------|
| `publish_rate` | float | 10.0 | 发布频率(Hz) |
| `simulation_mode` | string | "center" | 模拟模式 |
| `image_center_x` | int | 320 | 画面中心x坐标 |
| `image_center_y` | int | 240 | 画面中心y坐标 |
| `offset_x` | int | 20 | x方向偏移量 |
| `offset_y` | int | 20 | y方向偏移量 |
| `offset_direction` | string | "right" | 偏移方向 |
| `ball_detection/default_num` | int | 1 | 模拟检测到的球数量 |
| `car_detection/default_num` | int | 3 | 模拟检测到的车数量 |
| `car_detection/spacing_x` | int | 100 | 车辆x间距 |
| `car_detection/spacing_y` | int | 50 | 车辆y间距 |

## 输出示例

### Ball检测模式（control=1）
```yaml
header:
  seq: 105
  stamp: {secs: 1731162345, nsecs: 500123000}
  frame_id: "camera_link"
system_ok: True
ball_num: 1
ball_x: 320.0
ball_y: 240.0
ball_dis: 0.0
car_num: 0
car_x: []
car_y: []
car_dis: []
in_gripper: False
```

### Car检测模式（control=2）
```yaml
header:
  seq: 112
  stamp: {secs: 1731162350, nsecs: 102456000}
  frame_id: "camera_link"
system_ok: True
ball_num: 0
ball_x: 0.0
ball_y: 0.0
ball_dis: 0.0
car_num: 3
car_x: [220.0, 320.0, 420.0]
car_y: [190.0, 240.0, 290.0]
car_dis: [0.0, 0.0, 0.0]
in_gripper: False
```

## 测试

### 快速测试
```bash
# 终端1: 启动节点
roslaunch fake_cam_tracker fake_cam_tracker.launch

# 终端2: 发送控制指令并查看输出
rostopic pub -1 /cam_tracker/tracker_control std_msgs/UInt8 "data: 1"
rostopic echo /cam_tracker/info -n 1
```

### 集成测试
可以直接替换真实 cam_tracker 节点，与 mission_master_pkg 等其他节点配合使用。

## 注意事项

1. 该节点仅用于仿真测试，输出的数据是模拟数据
2. `ball_dis` 和 `car_dis` 始终输出0.0（深度信息预留接口）
3. `in_gripper` 始终输出False（可在配置文件中修改）
4. 修改配置文件后需要重启节点生效

## 依赖

- ROS Noetic
- cam_tracker (消息定义)
- std_msgs
- rospy
