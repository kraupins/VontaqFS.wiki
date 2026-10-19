@echo off
setlocal EnableExtensions
cd /d "%~dp0"
if not exist ".git\HEAD" (
  echo ERROR: Run this file from the extracted VontaqFS.wiki directory containing .git.
  pause
  exit /b 1
)
where git >nul 2>&1
if errorlevel 1 (
  echo ERROR: Git for Windows is not installed or not in PATH.
  pause
  exit /b 1
)
echo Publishing VontaqFS GitHub Wiki ONLY...
git add --all
if errorlevel 1 goto :failed
git diff --cached --quiet
if errorlevel 2 goto :failed
if errorlevel 1 (
  git commit -m "docs: update public Wiki for VontaqFS 0.2.3"
  if errorlevel 1 goto :failed
) else (
  echo No new Wiki changes to commit.
)
git push origin HEAD
if errorlevel 1 goto :failed
echo.
echo SUCCESS: Only the VontaqFS Wiki repository was pushed.
pause
exit /b 0
:failed
echo.
echo ERROR: Wiki push failed; nothing was force-pushed.
echo Review the Git output before retrying.
pause
exit /b 1
