@echo off
cd /d "%~dp0"
if exist "web\index.html" (
    "FriendRoom\FriendRoom.exe" --host 0.0.0.0 --web web
) else (
    "FriendRoom\FriendRoom.exe" --host 0.0.0.0
)
pause
