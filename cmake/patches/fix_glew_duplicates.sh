#!/bin/bash
# Script to fix GLEW duplicate definitions

echo "Fixing GLEW duplicate definitions..."
echo "Current directory: $(pwd)"

# Find the glew.c file
GLEW_C_FILE=$(find . -name "glew.c" -type f | head -1)

if [ -n "$GLEW_C_FILE" ] && [ -f "$GLEW_C_FILE" ]; then
    echo "Found GLEW source file: $GLEW_C_FILE"
    
    # Create backup
    cp "$GLEW_C_FILE" "$GLEW_C_FILE.backup"
    
    # Remove all duplicate function pointer declarations
    # Keep only the first occurrence of each
    awk '
    BEGIN { 
        seen_framebuffer = 0
        seen_fragment = 0
        seen_combiner = 0
        seen_rate = 0
    }
    /^PFNGLFRAMEBUFFERSHADINGRATEEXTPROC __glewFramebufferShadingRateEXT = NULL;$/ {
        seen_framebuffer++
        if (seen_framebuffer == 1) print $0
        next
    }
    /^PFNGLGETFRAGMENTSHADINGRATESEXTPROC __glewGetFragmentShadingRatesEXT = NULL;$/ {
        seen_fragment++
        if (seen_fragment == 1) print $0
        next
    }
    /^PFNGLSHADINGRATECOMBINEROPSEXTPROC __glewShadingRateCombinerOpsEXT = NULL;$/ {
        seen_combiner++
        if (seen_combiner == 1) print $0
        next
    }
    /^PFNGLSHADINGRATEEXTPROC __glewShadingRateEXT = NULL;$/ {
        seen_rate++
        if (seen_rate == 1) print $0
        next
    }
    { print }
    ' "$GLEW_C_FILE.backup" > "$GLEW_C_FILE"
    
    echo "GLEW duplicate definitions fixed in $GLEW_C_FILE."
    echo "Removed $(expr $(grep -c "PFNGLFRAMEBUFFERSHADINGRATEEXTPROC.*__glewFramebufferShadingRateEXT" "$GLEW_C_FILE.backup") - $(grep -c "PFNGLFRAMEBUFFERSHADINGRATEEXTPROC.*__glewFramebufferShadingRateEXT" "$GLEW_C_FILE")) duplicates."
else
    echo "Warning: glew.c not found in current directory tree, skipping fix."
    find . -name "*.c" -type f | head -10
fi