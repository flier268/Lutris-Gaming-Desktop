# Changelog

## v2.0.0 - Ubuntu 24.04 with Chinese Support and Taiwan NCHC Mirror

### Added
- **Ubuntu 24.04** support (upgraded from 22.04)
- **Chinese language support**:
  - Traditional Chinese (zh_TW) and Simplified Chinese (zh_CN) locales
  - Chinese fonts: Noto CJK, WenQuanYi, AR PL fonts
  - Fcitx5 input method with Chewing and Pinyin
  - IBus input method with Chinese tables
- **Taiwan NCHC mirror optimization**:
  - Uses `free.nchc.org.tw` for faster package downloads
  - Automatic mirror configuration during build and runtime
- **Enhanced desktop environment**:
  - Chinese-localized desktop shortcuts
  - Input method configuration tools
  - Font configuration optimization

### Changed
- **Lutris Installation Method**:
  - **Switched to Flatpak**: Now uses `flatpak install net.lutris.Lutris`
  - **Simplified dependencies**: Removed 10+ manual Python/GTK packages
  - **Better isolation**: Lutris runs in sandboxed environment
  - **Automatic updates**: Flatpak handles Lutris version management
- **Package updates**:
  - Replaced `ibus-table-chinese` with `ibus-table` + individual Chinese tables
  - Updated NVIDIA drivers from 470 to 535 series
  - Removed deprecated `libgconf-2-4` package
- **Configuration improvements**:
  - Added Fcitx5 configuration setup
  - Enhanced font rendering for CJK characters
  - Improved startup script with Chinese environment setup
  - Added Flatpak permissions configuration

### Fixed
- **Package availability issues**:
  - Fixed `ibus-table-chinese` not found error in Ubuntu 24.04
  - Added fallback Chinese input method table installation
  - Improved error handling for optional packages
- **Ubuntu 24.04 compatibility**:
  - Fixed `vulkan-utils` → `vulkan-tools`
  - Fixed `glx-utils` → integrated into `mesa-utils`
  - Fixed `libgl1-mesa-glx` → `libgl1-mesa-dev`
  - Fixed `libegl1-mesa` → `libegl1-mesa-dev`
  - Fixed `libasound2` → `libasound2t64` (time64 transition)
  - Added `mesa-vulkan-drivers` for Vulkan support

### Technical Details
- **Mirror configuration**: Automatic setup of Taiwan NCHC mirrors
- **Multi-stage build**: Optimized for Chinese language components
- **Input methods**: Dual support for IBus and Fcitx5
- **Timezone**: Default timezone set to Asia/Taipei
- **Language environment**: Full Chinese language environment variables

## v1.0.0 - Initial Release

### Features
- Ubuntu 22.04 base image
- Xfce desktop environment
- xRDP remote desktop access
- Lutris gaming platform
- Wine for Windows games
- Flatpak package management
- GPU support (NVIDIA/AMD)
- Multi-stage Docker build