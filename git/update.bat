@echo off
chcp 65001 >nul 2>&1

REM 设置UTF-8编码（可选，防止中文乱码）
setlocal enabledelayedexpansion

REM 检查是否在Git仓库中
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo Error: Not a git repository or git not installed.
    pause
    exit /b 1
)

REM 获取安全的时间格式（避免空格和特殊字符）
for /f "tokens=1-3 delims=/ " %%a in ("%date%") do (
    set YYYY=%%c
    set MM=%%a
    set DD=%%b
)
REM 处理时间，替换冒号为点
set TIME_NOW=%time%
set TIME_NOW=!TIME_NOW::=.! 
set TIME_NOW=!TIME_NOW: =0!  REM 补零

set COMMIT_DATE=%YYYY%-%MM%-%DD%_!TIME_NOW:~0,8!

REM 检查是否有改动
git status --porcelain >nul 2>&1
if errorlevel 1 (
    echo No changes detected. Nothing to commit.
    pause
    exit /b 0
)

REM 提交并推送
git add .
git commit -m "Auto-update: %COMMIT_DATE%"
if errorlevel 1 (
    echo Commit failed.
    pause
    exit /b 1
)

REM 询问是否推送（可选）
set /p PUSH_CONFIRM="Push to remote? (Y/N): "
if /i "!PUSH_CONFIRM!"=="Y" (
    git push
    if errorlevel 1 (
        echo Push failed.
        pause
        exit /b 1
    )
    echo All done. Pushed successfully.
) else (
    echo Commit created locally. Not pushed.
)

pause
exit /b 0