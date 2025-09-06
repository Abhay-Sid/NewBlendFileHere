# New Blender File Here - Behaviour Guide

## How It Works

This tool adds a "Blender File" option to your right-click → New context menu. When selected, it creates a new .blend file using your preferred Blender version's startup file as a template.

## Expected Behaviour

1. **Right-click in any folder** → **New** → **Blender File**
2. A new `.blend` file will be created with your custom settings
3. The file will inherit all your Blender preferences (themes, add-ons, default setup, etc.)

## Important Notes

- The tool uses your actual Blender startup file (`startup.blend`) located in:

%APPDATA%\Blender Foundation\Blender<version>\config\startup.blend


- If your startup file is missing, the tool will:
1. Attempt to generate one using Blender's command line interface
2. Fall back to a basic empty.blend file if generation fails

- After installation, you may need to:
- Restart Windows Explorer (via Task Manager)
- Or simply restart your computer

## Troubleshooting

If the "Blender File" option doesn't appear:

1. Verify the registry entry exists at:
2. Check that the FileName value points to a valid .blend file
3. Restart Windows Explorer from Task Manager
4. Ensure Blender is properly installed and file associations are set

## Uninstallation

When uninstalling, the tool will:
- Remove the "Blender File" context menu entry
- Clean up all registry entries it created
- Leave your Blender installations untouched

## License

This software is provided under the Creative Commons Zero v1.0 Universal license, meaning you are free to use, modify, and distribute it for any purpose.

For more information, visit the project repository or contact support.