# Quad SDK 版本变更说明

### [0.1.4] - 2026-12-03

- 适配不同平台地图导出
- Quad SDK 发布产物统一为 Windows x86、Linux x86_64 与 Linux arm64 三种，目录和 ZIP 使用 `Quad_<系统>_<架构>_<基线版本>_<定制>` 命名。
- 打包入口禁止在 Ubuntu 22.x 环境执行；Linux 发布包继续使用 Ubuntu 20.04 / GCC 9 ABI 基线。
- 机器人通信协议定义未变更。

### [1.3.0] - 2026-07-23

- Q25A 标准分支屏蔽定点直线导航、定点直线上楼梯、定点直线绕障与轨迹导航楼梯类型相关接口。
- 公共 SDK、CLI 和示例不再提供路线类型、绕障开关及定点导航障碍等待超时配置；既有定点导航恢复为自由定点模式。
- 机器人通信协议定义未变更。

### [1.1.4.3] - 2026-07-16

- `startLocalization(scene_name, initial_pose, ...)` 的日志补充实际下发场景与初始位姿，包括 `x/y/z`、四元数和 `yaw_deg`，便于排查定位 / 重定位坐标问题。
- 其它低频控制类 API 仅在 DEBUG 等级输出简要下发摘要；默认 INFO 日志不增加高频状态接收日志，避免影响运行性能和日志体积。
- 机器人通信协议定义未变更。

### [1.1.4.2] - 2026-07-03

- 定点导航 `PointNavigationOptions` 新增 `obstacle_timeout_s`，支持配置障碍等待超时时间并透传到 MOCTS `NavTask.obstacleBackTime`；默认 30 秒，与循迹导航一致。
- `quad_cli` 与 internal `nav_cli` 的定点导航流程新增障碍等待超时输入；接口规格书已补充相关说明。
- 机器人通信协议定义未变更。

### [1.1.4.1] - 2026-07-02

- `MappingModule` 新增 `getGnssInfo()` 与 `registerGnssInfoEvent()`，支持读取并订阅 `/PNS/GnssInfo` GNSS 定位信息。
- 新增公开类型 `GnssInfo`、`GnssFixStatus` 与 `GnssInfoEventCallback`；接口规格书已补充相关 API 与类型说明。
- `quad_cli` 增加 GNSS 信息查看与监听入口（菜单 56/57）。
- 定点导航新增 `PointNavigationOptions` 配置，支持设置路线类型 `RecordPathType::GROUND` / `RecordPathType::UPSTAIRS` 与绕障开关 `obstacle_back_enabled`，并透传到 MOCTS `NavTask.path_type`、`NavTask.obstacleBackEnabled`。
- `quad_cli` 与 internal `nav_cli` 的定点导航流程新增路线类型和绕障开关输入；默认地面路线、关闭绕障。
- 修复定点导航下发 `navTaskMode=2`（直线定点），与 MOCTS 协议语义对齐。
- 公开 facade 移除 `MotionMode::Assisted`；辅助模式仍可在 internal 层使用，公开 API 不再暴露该枚举值。
- 机器人通信协议定义同步 GNSS 与设备子类型相关字段；与本版本 SDK 配套使用时需确认设备侧协议版本一致。

### [0.2.0] - 2026-06-11

- 日志配置 API 拆分：移除统一 `Robot::setLogLevel()`，改为 `setConsoleLogLevel()`、`setFileLogLevel()` 与新增的 `setLogCallbackLevel()` 三路独立配置。
- `LogLevel` 新增 `OFF`，可关闭控制台、文件或日志回调输出；日志回调默认等级为 `OFF`，注册回调后需要显式调用 `setLogCallbackLevel()` 才会接收日志。
- 移除统一日志等级入口 `--log-level`、`ROBOT_QUAD_LOG_LEVEL`、`ROBOT_QUAD_P_LOG_LEVEL`；保留并使用 `--console-log-level`、`--file-log-level`、`ROBOT_QUAD_CONSOLE_LOG_LEVEL`、`ROBOT_QUAD_FILE_LOG_LEVEL` 分别配置控制台和文件日志。
- 对公开 API 中带有协议或 ABI 语义的数值类型做显式位宽对齐，便于跨平台头文件、文档和二进制集成保持一致。
- `RobotOptions::mqtt_port` 从 `int` 调整为 `uint16_t`，明确 MQTT 端口范围为 0-65535。
- `sdk_version_major()`、`sdk_version_minor()`、`sdk_version_patch()` 返回值从 `int` 调整为 `uint32_t`。
- 以下公开枚举显式指定底层类型为 `uint32_t`：`LogLevel`、`ErrorCode`、`ErrorDescriptionLanguage`、`AsyncCommandStatus`、`NavigationStatus`、`MapResourceEventType`。
- 调用方若只按枚举值比较、赋值或传参，通常无需改动；若代码依赖精确返回类型、枚举底层类型、重载选择、`static_assert` 或旧版本二进制 ABI，需要同步调整并重新编译。
- 机器人通信协议定义更新了导航状态上报消息字段映射；与旧版本协议解析组件或旧版本设备混用前，需要确认双方协议版本一致。
- 优化导航任务状态匹配，降低旧任务反馈影响新任务启动、停止和结果判断的概率。
- 导航启动条件不满足时，`startNavigation()` 会更快通过异步回调返回失败，并提供明确错误码：`NAV_START_LIDAR_ERROR`、`NAV_START_LIDAR_REBOOTING`、`NAV_START_NOT_STAND`、`NAV_START_NOT_WALK`。
- 发布包 `bin/` 目录不再内置 `nav_cli`、`quad_example_logging`、`quad_example_point_nav_workflow`；保留 `quad_cli`、`quad_example_multi_point_nav_queue` 与 `quad_example_multi_point_nav_queue_current_config.sh`，其他示例以源码形式随 `examples/` 发布。
- `quad_example_multi_point_nav_queue_current_config.sh` 支持从解压后的发布包目录直接运行，并可通过 `POINTS` 环境变量传入换行分隔的导航点列表。
- Linux 单平台打包完成后会生成对应平台目录与压缩包，例如 `Quad_x86_64/`、`Quad_x86_64_0.2.0.zip`、`Quad_arm64/` 或 `Quad_arm64_0.2.0.zip`。
- Linux 打包脚本在配置未变化时会复用已有构建配置，减少重复打包耗时。

### [0.1.4] - 2026-05-20

- 默认日志文件改为生成在当前可执行文件所在目录的 `logs/` 下，避免从不同工作目录启动时日志落点不一致。
- 日志模块每次初始化都会创建新的时间戳日志文件，命名格式为 `quad_sdk_YYYYMMDD_HHMMSS.log`；`setLogFilePath("")` 会恢复该默认策略。
- 新增公开环境变量 `ROBOT_QUAD_LOG_FILE` 覆盖默认日志路径。

### [0.1.3] - 2026-05-11

- 导航任务执行中再次调用 `startNavigation()` 会下发新的 `task_id` 顶替旧任务；旧启动命令的异步等待会返回 `SDK_COMMAND_SUPERSEDED`。
- 定点/循迹导航的异步完成条件改为基于缓存版本与 `navigation_state`，与门禁释放逻辑一致；接口规格书已补充门禁与停止流程说明。

### [0.1.2] - 2026-04-30

- 新增定位状态订阅能力，便于业务侧持续监听定位结果。
- `quad_cli` 增加定位状态监听入口，方便定位链路联调与排障。
- 放宽导航生命周期状态匹配条件，降低状态抖动导致流程误判的概率。

### [0.1.1] - 2026-04-28

- 定点导航示例与发布包示例统一为 `pose_nav_workflow` / `quad_example_point_nav_workflow`。
- CLI 定位状态输出增加 `yaw_degree`，便于定位姿态排查。
- README、发布包使用指南与 Linux 打包脚本同步更新，示例入口与术语保持一致。

### [0.1.0] - 2026-04-19

- 发布 `robot::sdk::quad` 对外动态库、公共头文件与标准 CMake Config 包。
- 提供 `quad_cli`、导航示例工程以及基础接入文档。
