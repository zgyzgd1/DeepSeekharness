; DeepSeek Harness Windows Installer
; Requires Inno Setup 6.x (https://jrsoftware.org/isinfo.php)

#define DshName "DeepSeek Harness"
#define DshVersion "0.1.0-rc.5"
#define DshPublisher "DeepSeek AI"
#define DshURL "https://github.com/deepseek-ai/deepseek-harness"

[Setup]
AppId={{DEEPSEEK-HARNESS-WEB}}
AppName={#DshName}
AppVersion={#DshVersion}
AppPublisher={#DshPublisher}
AppPublisherURL={#DshURL}
AppSupportURL={#DshURL}
AppUpdatesURL={#DshURL}
DefaultDirName={localappdata}\Programs\{#DshName}
DefaultGroupName={#DshName}
DisableProgramGroupPage=yes
OutputDir=..\dist\installer
OutputBaseFilename=dsh-web-setup-{#DshVersion}
Compression=lzma2/normal
SolidCompression=no
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
UninstallDisplayIcon={app}\start-web.bat

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: checkedonce
Name: "startup"; Description: "Start with Windows"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; The pre-built ZIP package (contains node, lib, config, node_modules, start/stop scripts)
Source: "..\dist\installer\dsh-web-portable-0.1.0-rc.5.zip"; DestDir: "{tmp}"; Flags: ignoreversion deleteafterinstall

[Dirs]
Name: "{app}"; Flags: uninsalwaysuninstall

[Run]
; Extract the ZIP to the install directory
Filename: "powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -Command ""Expand-Archive -Path '{tmp}\dsh-web-portable-0.1.0-rc.5.zip' -DestinationPath '{app}' -Force"""; StatusMsg: "Extracting files (this may take a minute)..."; Flags: runhidden waituntilterminated

[Icons]
Name: "{group}\DeepSeek Harness Web"; Filename: "{app}\start-web.bat"; WorkingDir: "{app}"; Comment: "Launch DeepSeek Harness web server"
Name: "{group}\Stop DeepSeek Harness Web"; Filename: "{app}\stop-web.bat"; WorkingDir: "{app}"; Comment: "Stop DeepSeek Harness web server"
Name: "{group}\{cm:UninstallProgram,DeepSeek Harness}"; Filename: "{uninstallexe}"
Name: "{userdesktop}\DeepSeek Harness Web"; Filename: "{app}\start-web.bat"; WorkingDir: "{app}"; Tasks: desktopicon; Comment: "Launch DeepSeek Harness web server"
Name: "{userstartup}\DeepSeek Harness Web"; Filename: "{app}\start-web.bat"; WorkingDir: "{app}"; Tasks: startup; Comment: "Launch DeepSeek Harness web server"

[UninstallRun]
Filename: "{app}\stop-web.bat"; Flags: runhidden; RunOnceId: "StopDshWeb"

[UninstallDelete]
Type: filesandordirs; Name: "{app}"
