; installer.iss
; New Blender File Here - register New -> Blender File using FileName -> user's startup.blend
; Version 0.4.2

[Setup]
AppName=New Blender File Here
AppVersion=0.4.3
DefaultDirName={autopf}\NewBlendFileHere
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\logo_01.ico
OutputBaseFilename=NewBlendFileHere_Installer_v0.4.3
Compression=lzma
SolidCompression=yes
SetupIconFile=logo_01.ico
PrivilegesRequired=admin

InfoBeforeFile=README.md
InfoAfterFile=behaviour.md

[Files]
Source: "logo_01.ico"; DestDir: "{app}"; Flags: ignoreversion
Source: "README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "behaviour.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "empty.blend"; DestDir: "{app}"; Flags: ignoreversion

[Registry]
; Store our template path for uninstallation
Root: HKCU; Subkey: "Software\NewBlendFileHere"; ValueType: string; ValueName: "TemplatePath"; ValueData: ""; Flags: uninsdeletekey

[UninstallDelete]
Type: filesandordirs; Name: "{app}"

[Code]
var
  PageSelect: TWizardPage;
  CmbVersions: TNewComboBox;
  ChkFallback: TNewCheckBox;
  ChkAddToPath: TNewCheckBox;
  ChkRefreshAssoc: TNewCheckBox;
  SelectedVersion: string;
  BlenderExePath: string;

function IsNumericVersion(const S: string): Boolean;
var
  i: Integer;
begin
  Result := False;
  if S = '' then Exit;
  for i := 1 to Length(S) do
  begin
    if not (((S[i] >= '0') and (S[i] <= '9')) or (S[i] = '.')) then
      Exit;
  end;
  Result := True;
end;

procedure FindBlenderVersions(List: TStrings);
var
  BasePath: string;
  FR: TFindRec;
begin
  List.Clear;
  BasePath := ExpandConstant('{userappdata}\Blender Foundation\Blender');
  if not DirExists(BasePath) then Exit;
  if FindFirst(BasePath + '\*', FR) then
  try
    repeat
      if (FR.Attributes and FILE_ATTRIBUTE_DIRECTORY) <> 0 then
      begin
        if (FR.Name <> '.') and (FR.Name <> '..') and IsNumericVersion(FR.Name) then
          List.Add(FR.Name);
      end;
    until not FindNext(FR);
  finally
    FindClose(FR);
  end;
end;

function FindBlenderExecutable(Version: string): string;
var
  Candidates: array[0..3] of string;
  i: Integer;
begin
  Result := '';
  
  // Common install locations for the chosen version
  Candidates[0] := ExpandConstant('{autopf}\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[1] := ExpandConstant('{pf32}\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[2] := ExpandConstant('{localappdata}\Programs\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[3] := ExpandConstant('{userappdata}\Blender Foundation\Blender\' + Version + '\blender.exe');

  for i := 0 to High(Candidates) do
  begin
    if (Candidates[i] <> '') and FileExists(Candidates[i]) then
    begin
      Result := Candidates[i];
      Exit;
    end;
  end;
end;

procedure InitializeWizard;
var
  Versions: TStringList;
  Highest: string;
  LblPath: TLabel;
begin
  PageSelect := CreateCustomPage(wpInfoBefore,
    'Choose Blender Version',
    'Select which Blender version''s startup.blend should be used for "New → Blender File".');

  CmbVersions := TNewComboBox.Create(PageSelect);
  CmbVersions.Parent := PageSelect.Surface;
  CmbVersions.Left := 0;
  CmbVersions.Top := ScaleY(8);
  CmbVersions.Width := ScaleX(320);
  CmbVersions.Style := csDropDownList;

  ChkFallback := TNewCheckBox.Create(PageSelect);
  ChkFallback.Parent := PageSelect.Surface;
  ChkFallback.Left := 0;
  ChkFallback.Top := CmbVersions.Top + CmbVersions.Height + ScaleY(10);
  ChkFallback.Width := PageSelect.SurfaceWidth;
  ChkFallback.Caption := 'If startup.blend is missing, attempt Blender CLI; otherwise use fallback empty.blend.';
  ChkFallback.Checked := True;

  ChkAddToPath := TNewCheckBox.Create(PageSelect);
  ChkAddToPath.Parent := PageSelect.Surface;
  ChkAddToPath.Left := 0;
  ChkAddToPath.Top := ChkFallback.Top + ChkFallback.Height + ScaleY(10);
  ChkAddToPath.Width := PageSelect.SurfaceWidth;
  ChkAddToPath.Caption := 'Add Blender to system PATH environment variable (recommended).';
  ChkAddToPath.Checked := True;

  ChkRefreshAssoc := TNewCheckBox.Create(PageSelect);
  ChkRefreshAssoc.Parent := PageSelect.Surface;
  ChkRefreshAssoc.Left := 0;
  ChkRefreshAssoc.Top := ChkAddToPath.Top + ChkAddToPath.Height + ScaleY(10);
  ChkRefreshAssoc.Width := PageSelect.SurfaceWidth;
  ChkRefreshAssoc.Caption := 'Refresh Blender file associations after installation (recommended).';
  ChkRefreshAssoc.Checked := True;

  LblPath := TLabel.Create(PageSelect);
  LblPath.Parent := PageSelect.Surface;
  LblPath.Left := 0;
  LblPath.Top := ChkRefreshAssoc.Top + ChkRefreshAssoc.Height + ScaleY(5);
  LblPath.Width := PageSelect.SurfaceWidth;
  LblPath.Caption := 'Note: Adding Blender to PATH allows running "blender" command from any location.';
  LblPath.WordWrap := True;

  Versions := TStringList.Create;
  try
    FindBlenderVersions(Versions);
    if Versions.Count > 0 then
    begin
      Versions.Sort;
      CmbVersions.Items.Assign(Versions);
      Highest := Versions[Versions.Count - 1];
      CmbVersions.ItemIndex := CmbVersions.Items.IndexOf(Highest);
      // Find the blender.exe path for the selected version
      BlenderExePath := FindBlenderExecutable(Highest);
    end
    else
    begin
      CmbVersions.Items.Add('(No Blender versions found in %APPDATA%)');
      CmbVersions.ItemIndex := 0;
      ChkFallback.Checked := True;
      ChkAddToPath.Enabled := False;
      ChkRefreshAssoc.Enabled := False;
    end;
  finally
    Versions.Free;
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = PageSelect.ID then
  begin
    if (CmbVersions.ItemIndex >= 0) and (Pos('(No Blender', CmbVersions.Items[CmbVersions.ItemIndex]) = 0) then
    begin
      SelectedVersion := CmbVersions.Items[CmbVersions.ItemIndex];
      // Update the blender.exe path for the selected version
      BlenderExePath := FindBlenderExecutable(SelectedVersion);
    end
    else
    begin
      SelectedVersion := '';
      BlenderExePath := '';
    end;
  end;
end;

function TryGenerateStartupWithBlender(Version: string; const TargetPath: string): Boolean;
var
  Params: string;
  RC: Integer;
  Candidates: array[0..3] of string;
  i: Integer;
  BlenderExe: string;
begin
  Result := False;
  
  // Escape single quotes in the target path for Python
  Params := '--background --factory-startup --python-expr "import bpy; bpy.ops.wm.save_mainfile(filepath=''' + TargetPath + ''')"';

  // Try plain 'blender' on PATH
  if Exec('blender', Params, '', SW_HIDE, ewWaitUntilTerminated, RC) and (RC = 0) then
  begin
    Result := FileExists(TargetPath);
    if Result then Exit;
  end;

  // Common install locations for the chosen version
  Candidates[0] := ExpandConstant('{autopf}\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[1] := ExpandConstant('{pf32}\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[2] := ExpandConstant('{localappdata}\Programs\Blender Foundation\Blender\' + Version + '\blender.exe');
  Candidates[3] := ExpandConstant('{userappdata}\Blender Foundation\Blender\' + Version + '\blender.exe');

  for i := 0 to High(Candidates) do
  begin
    BlenderExe := Candidates[i];
    if (BlenderExe <> '') and FileExists(BlenderExe) then
    begin
      if Exec(BlenderExe, Params, '', SW_HIDE, ewWaitUntilTerminated, RC) and (RC = 0) then
      begin
        Result := FileExists(TargetPath);
        if Result then Exit;
      end;
    end;
  end;
end;

function AddBlenderToPath(BlenderPath: string): Boolean;
var
  Path: string;
  BlenderDir: string;
begin
  Result := False;
  
  // Extract directory from full path
  BlenderDir := ExtractFileDir(BlenderPath);
  
  // Get current PATH
  if not RegQueryStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Path) then
    if not RegQueryStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', Path) then
      Exit;
  
  // Check if already in PATH
  if Pos(LowerCase(BlenderDir) + ';', LowerCase(Path) + ';') > 0 then
  begin
    Result := True;
    Exit;
  end;
  
  // Add to PATH
  Path := Path + ';' + BlenderDir;
  
  // Write back to registry
  if RegWriteStringValue(HKEY_LOCAL_MACHINE, 'SYSTEM\CurrentControlSet\Control\Session Manager\Environment', 'Path', Path) then
    Result := True
  else if RegWriteStringValue(HKEY_CURRENT_USER, 'Environment', 'Path', Path) then
    Result := True;
end;

procedure RefreshBlenderAssociations(BlenderPath: string);
var
  RC: Integer;
begin
  if FileExists(BlenderPath) then
  begin
    Exec(BlenderPath, '-r', '', SW_HIDE, ewWaitUntilTerminated, RC);
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  AppDataStartupPath: string;
  TemplatePathToSet: string;
begin
  if CurStep = ssPostInstall then
  begin
    if SelectedVersion <> '' then
      AppDataStartupPath := ExpandConstant('{userappdata}\Blender Foundation\Blender\' + SelectedVersion + '\config\startup.blend')
    else
      AppDataStartupPath := '';

    TemplatePathToSet := '';

    // If the user's startup exists, point to it (live path)
    if (AppDataStartupPath <> '') and FileExists(AppDataStartupPath) then
      TemplatePathToSet := AppDataStartupPath
    else
    begin
      // Try CLI generation only if user selected a version and allowed fallback
      if (SelectedVersion <> '') and ChkFallback.Checked and TryGenerateStartupWithBlender(SelectedVersion, AppDataStartupPath) then
        TemplatePathToSet := AppDataStartupPath;

      // If still nothing, fall back to bundled empty.blend if present
      if (TemplatePathToSet = '') and FileExists(ExpandConstant('{app}\empty.blend')) then
        TemplatePathToSet := ExpandConstant('{app}\empty.blend');
    end;

    if TemplatePathToSet <> '' then
    begin
      // Create .blend extension if it doesn't exist in HKEY_CURRENT_USER
      if not RegKeyExists(HKEY_CURRENT_USER, 'Software\Classes\.blend') then
        RegWriteStringValue(HKEY_CURRENT_USER, 'Software\Classes\.blend', '', 'Blender.File');
      
      if not RegKeyExists(HKEY_CURRENT_USER, 'Software\Classes\.blend\ShellNew') then
        RegWriteStringValue(HKEY_CURRENT_USER, 'Software\Classes\.blend\ShellNew', '', '');
      
      // Write to HKEY_CURRENT_USER instead of HKEY_CLASSES_ROOT
      RegWriteStringValue(HKEY_CURRENT_USER, 'Software\Classes\.blend\ShellNew', 'FileName', TemplatePathToSet);
      RegWriteStringValue(HKCU, 'Software\NewBlendFileHere', 'TemplatePath', TemplatePathToSet);
      
      // Add Blender to PATH if requested
      if ChkAddToPath.Checked and (BlenderExePath <> '') then
      begin
        if AddBlenderToPath(BlenderExePath) then
          Log('Blender added to PATH successfully')
        else
          Log('Failed to add Blender to PATH');
      end;
      
      // Refresh file associations if requested
      if ChkRefreshAssoc.Checked and (BlenderExePath <> '') then
      begin
        RefreshBlenderAssociations(BlenderExePath);
        Log('Blender file associations refreshed');
      end;
      
      MsgBox('New → Blender File registered.'#13#10 + 'Template: ' + TemplatePathToSet, mbInformation, MB_OK);
    end
    else
    begin
      MsgBox('Could not find or create a startup.blend for the selected version.'#13#10 +
             'No "New → Blender File" entry will be added.', mbError, MB_OK);
    end;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  OurSaved, Current: string;
begin
  if CurUninstallStep = usUninstall then
  begin
    OurSaved := '';
    Current := '';
    if RegQueryStringValue(HKCU, 'Software\NewBlendFileHere', 'TemplatePath', OurSaved) then
    begin
      // Check HKEY_CURRENT_USER instead of HKEY_CLASSES_ROOT
      if RegQueryStringValue(HKEY_CURRENT_USER, 'Software\Classes\.blend\ShellNew', 'FileName', Current) then
      begin
        if (Current <> '') and (CompareText(Current, OurSaved) = 0) then
          RegDeleteValue(HKEY_CURRENT_USER, 'Software\Classes\.blend\ShellNew', 'FileName');
      end;
    end;
    RegDeleteKeyIncludingSubkeys(HKCU, 'Software\NewBlendFileHere');
  end;
end;