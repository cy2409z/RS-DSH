; Custom NSIS header for the RS-DSH installer (electron-builder picks up
; assets/installer.nsh as `nsis.include`). It is inserted before the installer
; script proper, so the defines below take effect there.

; electron-builder keeps a copy of the installer for its updater in
; %LOCALAPPDATA%\<npm name>-updater. Every folder this app owns is named after
; the product instead: RS-DSH.
!ifdef APP_INSTALLER_STORE_FILE
  !undef APP_INSTALLER_STORE_FILE
!endif
!define APP_INSTALLER_STORE_FILE "RS-DSH\updater\installer.exe"

!macro customInstall
  ; Folders earlier builds left behind: the npm name, then the old product name.
  RMDir /r "$LOCALAPPDATA\dsh-ssh-desktop-updater"
  RMDir /r "$LOCALAPPDATA\DSH SSH Desktop\updater"
!macroend

!macro customUnInstall
  ; Only the installer copy; saved connections and logs stay, like app data.
  RMDir /r "$LOCALAPPDATA\RS-DSH\updater"
  RMDir "$LOCALAPPDATA\RS-DSH"
!macroend
