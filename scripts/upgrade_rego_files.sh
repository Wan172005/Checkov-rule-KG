#!/bin/bash

# Script to upgrade all intent.rego files to the newer version

# Set the base directory
BASE_DIR="/Users/roman/vsc/thesis/generated"

# Check if opa is installed
if ! command -v opa &> /dev/null; then
    echo "Error: 'opa' command not found. Please install Open Policy Agent first."
    echo "You can install it with: brew install opa"
    exit 1
fi

echo "Searching for intent.rego files in $BASE_DIR..."

# Find all intent.rego files in subdirectories
# Use a more compatible approach instead of mapfile
REGO_FILES=($(find "$BASE_DIR" -type f -name "intent.rego"))

# Check if any files were found
if [ ${#REGO_FILES[@]} -eq 0 ]; then
    echo "No intent.rego files found in $BASE_DIR"
    exit 0
fi

echo "Found ${#REGO_FILES[@]} intent.rego files to upgrade."
echo "Starting upgrade process..."

# Process each file
SUCCESSFUL=0
FAILED=0

for file in "${REGO_FILES[@]}"; do
    echo "Processing: $file"
    
    # Check if file exists and is readable
    if [ ! -r "$file" ]; then
        echo "  ❌ Error: Cannot read file $file"
        ((FAILED++))
        continue
    fi
    
    # Make a backup of the original file
    cp "$file" "${file}.backup"
    
    # Run the opa format command
    if opa fmt --write --v0-v1 "$file" &> /dev/null; then
        echo "  ✅ Successfully upgraded $file"
        ((SUCCESSFUL++))
    else
        echo "  ❌ Failed to upgrade $file"
        # Restore from backup if failed
        mv "${file}.backup" "$file"
        ((FAILED++))
        continue
    fi
    
    # Remove backup if successful
    rm "${file}.backup"
done

# Print summary
echo ""
echo "Upgrade process completed."
echo "✅ Successfully upgraded: $SUCCESSFUL files"
echo "❌ Failed to upgrade: $FAILED files"

if [ $FAILED -gt 0 ]; then
    exit 1
else
    exit 0
fi
