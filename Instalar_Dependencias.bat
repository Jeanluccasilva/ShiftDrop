@echo off
where winget >nul 2>nul || (echo Winget nao encontrado.& pause & exit /b 1)
winget install --id TheDocumentFoundation.LibreOffice -e --accept-source-agreements --accept-package-agreements
winget install --id oschwartz10612.Poppler -e --accept-source-agreements --accept-package-agreements
winget install --id ImageMagick.ImageMagick -e --accept-source-agreements --accept-package-agreements
echo Dependencias instaladas. Reinicie o ShiftDrop.
pause
