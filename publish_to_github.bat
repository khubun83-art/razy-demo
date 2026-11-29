@echo off
setlocal
cd /d "%~dp0"

where git >nul 2>&1
if errorlevel 1 (
  echo Git is not installed or not on PATH.
  echo Install Git for Windows, then run this file again.
  pause
  exit /b 1
)

rem Scope this trust setting to this script only; do not change global Git config.
set "GIT_CONFIG_COUNT=1"
set "GIT_CONFIG_KEY_0=safe.directory"
set "GIT_CONFIG_VALUE_0=%CD%"

if not exist ".git" (
  git init -b main
  if errorlevel 1 goto failed
)

git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
  echo This folder does not contain a usable Git repository.
  goto failed
)

rem Refuse to continue if the local credential file is not ignored.
git check-ignore -q -- "token,git.txt"
if errorlevel 1 (
  echo token,git.txt is not ignored. Stop to avoid publishing a credential.
  goto failed
)

git remote get-url origin >nul 2>&1
if errorlevel 1 (
  git remote add origin https://github.com/khubun83-art/razy-demo.git
) else (
  git remote set-url origin https://github.com/khubun83-art/razy-demo.git
)
if errorlevel 1 goto failed

git branch -M main
if errorlevel 1 goto failed

git add -A
if errorlevel 1 goto failed

git diff --cached --quiet
if %ERRORLEVEL%==1 (
  git commit -m "Publish Career Guide project"
  if errorlevel 1 goto failed
) else if not %ERRORLEVEL%==0 (
  echo Git could not check the staged changes.
  goto failed
)

echo Checking for commits already on GitHub...
git fetch origin
if errorlevel 1 goto failed

git show-ref --verify --quiet refs/remotes/origin/main
if errorlevel 1 goto push

git merge-base HEAD origin/main >nul 2>&1
if errorlevel 1 (
  echo Combining the existing GitHub history with this project...
  git merge --no-edit --allow-unrelated-histories origin/main
) else (
  git rebase origin/main
)
if errorlevel 1 (
  echo Git could not combine the histories automatically.
  echo Resolve the reported conflicts, then run this file again.
  goto failed
)

:push
echo Pushing project to GitHub. Sign in through Git Credential Manager if asked.
git push -u origin main
if errorlevel 1 goto failed

echo.
echo Upload complete: https://github.com/khubun83-art/razy-demo
pause
exit /b 0

:failed
echo.
echo Upload did not finish. Check the Git message above and try again.
pause
exit /b 1
