# Ubuntu 24.04 Package Changes

This document tracks package name changes between Ubuntu 22.04 and 24.04.

## Graphics and Vulkan Packages

### Deprecated/Removed in Ubuntu 24.04:
- `vulkan-utils` → `vulkan-tools`
- `glx-utils` → Removed (functionality in mesa-utils)
- `libegl1-mesa` → `libegl1-mesa-dev`
- `libgl1-mesa-glx` → `libgl1-mesa-dev` 
- `libglu1-mesa` → `libglu1-mesa-dev`

### Audio Packages:
- `libasound2` → `libasound2t64` (transition package)

## Package Replacements Applied:

```dockerfile
# OLD (Ubuntu 22.04)
vulkan-utils
glx-utils  
libegl1-mesa
libgl1-mesa-glx
libglu1-mesa
libasound2

# NEW (Ubuntu 24.04)
vulkan-tools
mesa-vulkan-drivers
libegl1-mesa-dev
libgl1-mesa-dev
libglu1-mesa-dev
libasound2t64
```

## Notes:
- `mesa-utils` provides most GL utilities previously in `glx-utils`
- `mesa-vulkan-drivers` provides Vulkan support for Mesa
- Development packages (`-dev`) are needed for runtime libraries in Ubuntu 24.04
- `t64` suffix packages are time64 transition packages for compatibility