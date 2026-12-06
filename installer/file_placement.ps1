# create Symbolic Links
sudo New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\AppData\Local\nvim -Target $env:USERPROFILE\dotfiles\.config\nvim\

sudo New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\.gitconfig -Target $env:USERPROFILE\dotfiles\.gitconfig

sudo New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\.gitignore_global -Target $env:USERPROFILE\dotfiles\.gitignore_global

sudo New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\.config\powershell -Target $env:USERPROFILE\dotfiles\dot_win\.config\powershell\

sudo New-Item -ItemType SymbolicLink -Path $env:USERPROFILE\.config\wezterm -Target $env:USERPROFILE\dotfiles\.config\wezterm\

sudo Copy-Item -Force -Path $env:USERPROFILE\dotfiles\dot_win\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState/settings.json -Destination $env:USERPROFILE\AppData\Local\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\

$shortcut=(New-Object -ComObject WScript.Shell).CreateShortcut("[Environment]::GetFolderPath('Startup')\ime-ahk-v2.ahk")
$shortcut.TargetPath="$env:USERPROFILE\dotfiles\dot_win\AutoHotkey\ime-ahk-v2.ahk.ahk"
$shortcut.Save()
