#!/bin/bash

# Fcitx5 setup script for Chinese input

# Create fcitx5 config directory
mkdir -p ~/.config/fcitx5

# Configure fcitx5 profile
cat > ~/.config/fcitx5/profile << 'EOF'
[Groups/0]
# Group Name
Name=Default
# Layout
Default Layout=us
# Default Input Method
DefaultIM=chewing

[Groups/0/Items/0]
# Name
Name=keyboard-us
# Layout
Layout=

[Groups/0/Items/1]
# Name
Name=chewing
# Layout
Layout=

[GroupOrder]
0=Default
EOF

# Configure fcitx5 config
cat > ~/.config/fcitx5/config << 'EOF'
[Hotkey]
# Enumerate when press trigger key repeatedly
EnumerateWithTriggerKeys=True
# Temporally switch between first and current Input Method
AltTriggerKeys=
# Enumerate Input Method Forward
EnumerateForwardKeys=
# Enumerate Input Method Backward
EnumerateBackwardKeys=
# Skip first input method while enumerating
EnumerateSkipFirst=False
# Enumerate Input Method Group Forward
EnumerateGroupForwardKeys=
# Enumerate Input Method Group Backward
EnumerateGroupBackwardKeys=
# Activate Input Method
ActivateKeys=
# Deactivate Input Method
DeactivateKeys=
# Toggle Input Method
ToggleKeys=
# Default Previous page
PrevPage=Up Prior
# Default Next page
NextPage=Down Next
# Default Previous Candidate
PrevCandidate=Shift+Tab
# Next Candidate
NextCandidate=Tab
# Toggle embedded preedit
TogglePreedit=Control+Alt+P

[Hotkey/TriggerKeys]
0=Control+space
1=Zenkaku_Hankaku
2=Hangul

[Behavior]
# Active By Default
ActiveByDefault=False
# Share Input State
ShareInputState=All
# Show preedit in application
PreeditEnabledByDefault=True
# Show Input Method Information when switch input method
ShowInputMethodInformation=True
# Show Input Method Information when changing focus
ShowInputMethodInformationWhenFocusIn=False
# Show compact input method information
CompactInputMethodInformation=True
# Show first input method information
ShowFirstInputMethodInformation=True
# Default page size
DefaultPageSize=5
# Override Xkb Option
OverrideXkbOption=False
# Custom Xkb Option
CustomXkbOption=
# Force Enabled Addons
EnabledAddons=
# Force Disabled Addons
DisabledAddons=
# Preload input method to be used by default
PreloadInputMethod=True
# Allow input method in the password field
AllowInputMethodForPassword=False
# Show preedit text when typing password
PreeditInPassword=False
EOF

# Fcitx5 setup completed
echo "Fcitx5 configuration files created successfully"