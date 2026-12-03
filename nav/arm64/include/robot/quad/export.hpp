#ifndef ROBOT_QUAD_EXPORT_HPP
#define ROBOT_QUAD_EXPORT_HPP

#if defined(_WIN32)
#  ifdef ROBOT_QUAD_BUILDING
#    define ROBOT_QUAD_API __declspec(dllexport)
#  elif defined(ROBOT_QUAD_NO_IMPORT)
#    define ROBOT_QUAD_API
#  else
#    define ROBOT_QUAD_API __declspec(dllimport)
#  endif
#elif defined(ROBOT_QUAD_BUILDING) && (defined(__GNUC__) || defined(__clang__))
#  define ROBOT_QUAD_API __attribute__((visibility("default")))
#else
#  define ROBOT_QUAD_API
#endif

#endif  // ROBOT_QUAD_EXPORT_HPP
