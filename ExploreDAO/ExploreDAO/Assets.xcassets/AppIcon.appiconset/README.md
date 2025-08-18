# App Icon Setup

The `app_icon.svg` file contains the ExploreDAO logo designed for use as the iOS app icon.

## Converting to PNG

To use this as your app icon, you need to convert the SVG to PNG format at 1024x1024 pixels.

### Option 1: Online Converter
1. Use an online SVG to PNG converter like:
   - https://convertio.co/svg-png/
   - https://cloudconvert.com/svg-to-png
   - https://www.aconvert.com/image/svg-to-png/

2. Upload the `app_icon.svg` file
3. Set output size to 1024x1024 pixels
4. Download the PNG file
5. Rename it to `app_icon.png` and place it in this directory

### Option 2: Command Line (macOS)
If you have ImageMagick installed:
```bash
convert app_icon.svg -resize 1024x1024 app_icon.png
```

### Option 3: Design Software
- **Sketch**: Import SVG and export as PNG
- **Figma**: Import SVG and export as PNG
- **Adobe Illustrator**: Import SVG and export as PNG

## Adding to Xcode
1. Drag the `app_icon.png` file into the AppIcon asset catalog in Xcode
2. Xcode will automatically generate all required sizes
3. Clean and rebuild your project

## Note
The current Contents.json is configured for a universal iOS app icon. The SVG provides a clean, scalable version that can be converted to any size needed.
