#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/../../../../../.." && pwd)"

# 客户可按现场环境修改下方默认配置，也可以在执行脚本时通过环境变量覆盖：
#   ROBOT_IP=192.168.3.20 SCENE_NAME=430 ./quad_example_multi_point_nav_queue_current_config.sh
#   ADVANCE_AFTER_MS=2000 ./quad_example_multi_point_nav_queue_current_config.sh
#   POINTS=$'point_1,1,0,0,1,0.01,0.001,-0.006\npoint_2,2,0,0,1,0.01,0.001,-0.004' ./quad_example_multi_point_nav_queue_current_config.sh
#
# EXE:
#   导航示例程序路径。安装包内脚本位于 bin 目录，默认执行同目录下的
#   quad_example_multi_point_nav_queue；源码树调试运行时会回退到
#   output/build-debug-offline/quad_example_multi_point_nav_queue。
# ROBOT_IP:
#   机器人 IP 地址。
# SCENE_NAME:
#   导航使用的场景名称，需要与机器人中已有地图场景一致。
# ADVANCE_AFTER_MS:
#   提前下发模式。0 表示关闭；大于 0 时，当前点执行指定毫秒数后直接下发下一个点。
# FINISH_TIMEOUT_MS:
#   普通模式下单个导航点等待终态的超时时间，单位毫秒。
# POINTS:
#   多个导航点配置，每行一个点，格式为 name,x,y,z,qw,qx,qy,qz。
print_usage() {
  cat <<EOF
Usage:
  ROBOT_IP=192.168.3.20 SCENE_NAME=430 ${0##*/}
  ADVANCE_AFTER_MS=2000 ${0##*/}
  POINTS=\$'point_1,1,0,0,1,0.01,0.001,-0.006\\npoint_2,2,0,0,1,0.01,0.001,-0.004' ${0##*/}

Environment:
  EXE                multi_point_nav_queue executable path
  ROBOT_IP           robot IP, default: 192.168.3.20
  SCENE_NAME         scene name, default: 430
  ADVANCE_AFTER_MS   advance dispatch delay, default: 0
  FINISH_TIMEOUT_MS  per-point finish timeout, default: 10000
  POINTS             newline-separated point specs, each as name,x,y,z,qw,qx,qy,qz
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  print_usage
  exit 0
fi

if [[ $# -ne 0 ]]; then
  echo "unexpected arguments: $*" >&2
  print_usage >&2
  exit 2
fi

PACKAGE_BIN_EXE="${SCRIPT_DIR}/quad_example_multi_point_nav_queue"
PACKAGE_BIN_EXE_WIN="${SCRIPT_DIR}/quad_example_multi_point_nav_queue.exe"
PACKAGE_ROOT_EXE="${SCRIPT_DIR}/bin/quad_example_multi_point_nav_queue"
PACKAGE_ROOT_EXE_WIN="${SCRIPT_DIR}/bin/quad_example_multi_point_nav_queue.exe"
SOURCE_TREE_EXE="${REPO_ROOT}/output/build-debug-offline/quad_example_multi_point_nav_queue"

DEFAULT_EXE="${PACKAGE_BIN_EXE}"
if [[ ! -x "${DEFAULT_EXE}" && -x "${PACKAGE_BIN_EXE_WIN}" ]]; then
  DEFAULT_EXE="${PACKAGE_BIN_EXE_WIN}"
fi
if [[ ! -x "${DEFAULT_EXE}" && -x "${PACKAGE_ROOT_EXE}" ]]; then
  DEFAULT_EXE="${PACKAGE_ROOT_EXE}"
fi
if [[ ! -x "${DEFAULT_EXE}" && -x "${PACKAGE_ROOT_EXE_WIN}" ]]; then
  DEFAULT_EXE="${PACKAGE_ROOT_EXE_WIN}"
fi
if [[ ! -x "${DEFAULT_EXE}" && -x "${SOURCE_TREE_EXE}" ]]; then
  DEFAULT_EXE="${SOURCE_TREE_EXE}"
fi

EXE="${EXE:-${DEFAULT_EXE}}"
ROBOT_IP="${ROBOT_IP:-192.168.3.20}"
SCENE_NAME="${SCENE_NAME:-430}"
ADVANCE_AFTER_MS="${ADVANCE_AFTER_MS:-0}"
FINISH_TIMEOUT_MS="${FINISH_TIMEOUT_MS:-10000}"

if [[ ! -x "${EXE}" ]]; then
  echo "executable not found: ${EXE}" >&2
  echo "expected packaged executable: ${PACKAGE_BIN_EXE}" >&2
  echo "or Windows packaged executable: ${PACKAGE_BIN_EXE_WIN}" >&2
  echo "or, when running from an extracted package root: ${PACKAGE_ROOT_EXE}" >&2
  echo "or Windows extracted package root: ${PACKAGE_ROOT_EXE_WIN}" >&2
  echo "source-tree fallback: ${SOURCE_TREE_EXE}" >&2
  echo "build source-tree fallback with: cmake --build --preset linux-debug-offline --target quad_example_multi_point_nav_queue -j" >&2
  exit 1
fi

default_points=(
  "point_1,1,0,0,1.000,0.010,0.001,-0.006"
  "point_2,2,0,0,1,0.010,0.001,-0.004"
  "point_3,0,0,0,0.872,0.017,0.004,0.489"
)

points=("${default_points[@]}")
if [[ -n "${POINTS:-}" ]]; then
  points=()
  while IFS= read -r point; do
    if [[ -n "${point}" ]]; then
      points+=("${point}")
    fi
  done <<< "${POINTS}"
fi

if [[ ${#points[@]} -eq 0 ]]; then
  echo "POINTS did not contain any non-empty point specs." >&2
  exit 2
fi

cmd=(
  "${EXE}"
  --robot-ip "${ROBOT_IP}"
  --scene "${SCENE_NAME}"
  --finish-timeout-ms "${FINISH_TIMEOUT_MS}"
)

for point in "${points[@]}"; do
  cmd+=(--point "${point}")
done

if [[ "${ADVANCE_AFTER_MS}" != "0" ]]; then
  cmd+=(--advance-after-ms "${ADVANCE_AFTER_MS}")
fi

exec "${cmd[@]}"
