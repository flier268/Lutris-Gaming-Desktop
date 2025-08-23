#!/bin/bash

# VirtualGL setup script for Docker/VNC environment
# This configures VirtualGL to work with software GLX in VNC

echo "Setting up VirtualGL for VNC environment..."

# For Docker/VNC environments, we need to use software rendering fallback
# since there's no physical :0 display

# Set environment variables for software OpenGL with VirtualGL compatibility
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_GL_VERSION_OVERRIDE=3.3
export MESA_GLSL_VERSION_OVERRIDE=330
export VGL_FORCEALPHA=1

# Create a simple vglrun wrapper that enables software rendering
cat > /usr/local/bin/vglrun-docker << 'EOF'
#!/bin/bash
# VirtualGL wrapper for Docker/VNC environments
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_GL_VERSION_OVERRIDE=3.3
export MESA_GLSL_VERSION_OVERRIDE=330
exec "$@"
EOF

chmod +x /usr/local/bin/vglrun-docker

echo "VirtualGL Docker wrapper configured"
echo "Use 'vglrun-docker <application>' or set LIBGL_ALWAYS_SOFTWARE=1"