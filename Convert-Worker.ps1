param([Parameter(Mandatory=$true)][string]$JobFile)
# Worker assíncrono. Concebido, idealizado e desenvolvido por Jean Lucca Machado da Silva.
. (Join-Path $PSScriptRoot 'ShiftDrop-Conversion.ps1')
Add-Type -AssemblyName System.Windows.Forms;Add-Type -AssemblyName System.Drawing
$n=New-Object Windows.Forms.NotifyIcon;$n.Icon=[Drawing.SystemIcons]::Application;$n.Text='ShiftDrop Local v2.9';$n.Visible=$true
$officeMutex=$null
try{$j=Get-Content -LiteralPath $JobFile -Raw|ConvertFrom-Json;$t=Get-Date;$ext=[IO.Path]::GetExtension([string]$j.Source).ToLowerInvariant();if($ext -in @('.doc','.docx','.odt','.xls','.xlsx','.ods','.ppt','.pptx','.odp')){$officeMutex=New-Object Threading.Mutex($false,'ShiftDrop_LibreOffice_Queue');$officeMutex.WaitOne()|Out-Null};Convert-Local ([string]$j.Source) ([string]$j.Target);$sec=[Math]::Max(1,[int]((Get-Date)-$t).TotalSeconds);$n.BalloonTipIcon='Info';$n.BalloonTipTitle='ShiftDrop: concluido';$n.BalloonTipText=([IO.Path]::GetFileName($j.Source)+" para $($j.Target) em $sec s");$n.ShowBalloonTip(3500);Start-Sleep 4}catch{$n.BalloonTipIcon='Error';$n.BalloonTipTitle='ShiftDrop: falha';$n.BalloonTipText=$_.Exception.Message;$n.ShowBalloonTip(6000);Start-Sleep 7}finally{if($officeMutex){$officeMutex.ReleaseMutex();$officeMutex.Dispose()};$n.Visible=$false;$n.Dispose();Remove-Item $JobFile -Force -ErrorAction SilentlyContinue}
