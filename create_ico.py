#!/usr/bin/env python3
"""Convert multiple PNG files to a single ICO file."""
from PIL import Image
import sys
import os

def create_ico_from_pngs(png_files, output_ico):
    """Create an ICO file from multiple PNG files of different sizes."""
    images = []
    
    for png_file in png_files:
        if os.path.exists(png_file):
            img = Image.open(png_file)
            images.append(img)
            print(f"Added {png_file} ({img.size[0]}x{img.size[1]})")
        else:
            print(f"Warning: {png_file} not found")
    
    if images:
        # Save as ICO with all sizes
        images[0].save(output_ico, format='ICO', sizes=[(img.size[0], img.size[1]) for img in images])
        print(f"Created {output_ico} with {len(images)} icon sizes")
        return True
    else:
        print("Error: No images found to create ICO")
        return False

if __name__ == "__main__":
    # PNG files in order of size
    png_files = [
        "temp_icon_16.png",
        "temp_icon_32.png",
        "temp_icon_48.png",
        "temp_icon_64.png",
        "temp_icon_128.png",
        "temp_icon_256.png"
    ]
    
    output_ico = "windows/runner/resources/app_icon.ico"
    
    # Create output directory if it doesn't exist
    os.makedirs(os.path.dirname(output_ico), exist_ok=True)
    
    success = create_ico_from_pngs(png_files, output_ico)
    sys.exit(0 if success else 1)
