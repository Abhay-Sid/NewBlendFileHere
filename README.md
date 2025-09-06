# New Blender File Here

A Windows shell extension that adds a "Blender File" option to the right-click → New context menu.

## Features

- Creates new .blend files with your custom Blender settings
- Uses your actual Blender startup file as a template
- Supports multiple Blender versions
- Automatic fallback if startup file is missing
- Clean uninstallation

## How It Works

This tool registers a new file type association for .blend files and adds it to Windows' "New" menu. When you select "Blender File" from the context menu, it creates a new file using your preferred Blender version's startup file as a template.

## System Requirements

- Windows 10 or 11
- Blender 2.8 or newer
- Administrator privileges for installation

## Installation Process

1. The installer will detect your Blender versions
2. Select which version's startup file to use as template
3. Choose additional options:
   - Add Blender to system PATH (recommended)
   - Refresh file associations after installation (recommended)
4. Complete the installation

## Benefits

- Every new .blend file maintains your custom workspace
- No more manually saving your projetc file through annoying save as dialong box.
- Maintain consistency across projects
- Save time when starting new Blender projects

## Notes

- After installation, you may need to restart Windows Explorer or your computer for changes to take effect
- The tool only adds to the context menu - it doesn't modify your Blender installation
- Your original startup.blend files remain untouched

## Support

If you encounter issues:
1. Check that your Blender installation is complete
2. Verify the selected version has a valid startup file
3. Ensure you have administrator privileges

## License

This project is released under the Creative Commons Zero v1.0 Universal (CC0 1.0) license. This means you can use, modify, and distribute this software for any purpose without any restrictions.

For more help, consult the documentation or visit the project repository.

---

Click Next to continue with installation.