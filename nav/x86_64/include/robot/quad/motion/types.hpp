#ifndef ROBOT_PUBLIC_QUAD_MOTION_TYPES_HPP
#define ROBOT_PUBLIC_QUAD_MOTION_TYPES_HPP

/**
 * @file motion/types.hpp
 * @brief Quad SDK 运动域类型定义。
 */

#include <cstdint>

namespace robot {
namespace quad {

/** @brief 机器人运动模式。 */
enum class MotionMode : uint32_t {
    Manual = 0,        /**< 手动控制模式。 */
    Navigation = 2,    /**< 导航模式。 */
};

}  // namespace quad
}  // namespace robot

#endif  // ROBOT_PUBLIC_QUAD_MOTION_TYPES_HPP
