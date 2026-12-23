# Motor local do ShiftDrop.
# Concebido, idealizado e desenvolvido por Jean Lucca Machado da Silva.
function Find-Tool([string]$Name,[string[]]$Known){
  $c=Get-Command $Name -ErrorAction SilentlyContinue;if($c){return $c.Source}
  foreach($p in $Known){if($p -and (Test-Path -LiteralPath $p)){return $p}}
  foreach($root in @("$env:LOCALAPPDATA\Microsoft\WinGet\Packages","$env:LOCALAPPDATA\Microsoft\WinGet\Links")){
    if(Test-Path -LiteralPath $root){$x=Get-ChildItem -LiteralPath $root -Filter $Name -File -Recurse -ErrorAction SilentlyContinue|Select-Object -First 1;if($x){return $x.FullName}}
  }
  return $null
}
function Refresh-Tools{
  $script:LO=Find-Tool 'soffice.exe' @("$env:ProgramFiles\LibreOffice\program\soffice.exe","${env:ProgramFiles(x86)}\LibreOffice\program\soffice.exe")
  $script:PPM=Find-Tool 'pdftoppm.exe' @()
  $script:TEXT=Find-Tool 'pdftotext.exe' @()
  $script:MAGICK=Find-Tool 'magick.exe' @()
}
function Unique-Path([string]$p){if(!(Test-Path -LiteralPath $p)){return $p};$d=[IO.Path]::GetDirectoryName($p);$n=[IO.Path]::GetFileNameWithoutExtension($p);$e=[IO.Path]::GetExtension($p);$i=1;do{$q=Join-Path $d "$n ($i)$e";$i++}while(Test-Path -LiteralPath $q);$q}
function Get-Targets([string]$f){switch([IO.Path]::GetExtension($f).ToLowerInvariant()){'.doc'{@('PDF','ODT','TXT','HTML')} '.docx'{@('PDF','ODT','TXT','HTML')} '.odt'{@('PDF','DOCX','TXT','HTML')} '.pdf'{@('DOCX','JPEG','PNG','TXT')} '.xls'{@('PDF','CSV','ODS','DOCX')} '.xlsx'{@('PDF','CSV','ODS','DOCX')} '.ods'{@('PDF','CSV','XLSX','DOCX')} '.ppt'{@('PDF','ODP','PNG')} '.pptx'{@('PDF','ODP','PNG')} '.odp'{@('PDF','PPTX','PNG')} '.jpg'{@('PDF','WEBP','PNG','BMP')} '.jpeg'{@('PDF','WEBP','PNG','BMP')} '.png'{@('PDF','WEBP','JPEG','BMP')} default{@()}}}
function Convert-LO([string]$src,[string]$fmt,[string]$ext){Refresh-Tools;if(!$script:LO){throw 'LibreOffice nao encontrado.'};$tmp=Join-Path $env:TEMP ('SD_'+[guid]::NewGuid().ToString('N'));New-Item -ItemType Directory $tmp|Out-Null;try{& $script:LO '--headless' '--nologo' '--nodefault' '--nofirststartwizard' '--nolockcheck' '--convert-to' $fmt '--outdir' $tmp $src|Out-Null;$made=Get-ChildItem $tmp -File|Select-Object -First 1;if(!$made){throw 'O LibreOffice nao criou a saida.'};$out=Unique-Path (Join-Path ([IO.Path]::GetDirectoryName($src)) ([IO.Path]::GetFileNameWithoutExtension($src)+$ext));Move-Item $made.FullName $out;return $out}finally{Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue}}
function Convert-Local([string]$src,[string]$target){Refresh-Tools;$valid=@(Get-Targets $src);if($target -notin $valid){throw 'Destino incompativel.'};$e=[IO.Path]::GetExtension($src).ToLowerInvariant();$d=[IO.Path]::GetDirectoryName($src);$b=[IO.Path]::GetFileNameWithoutExtension($src)
 if($e -eq '.pdf'){
  if($target -in @('PNG','JPEG')){if(!$script:PPM){throw 'Poppler nao encontrado.'};$tmp=Join-Path $env:TEMP ('SDPDF_'+[guid]::NewGuid().ToString('N'));New-Item -ItemType Directory $tmp|Out-Null;try{$pre=Join-Path $tmp 'page';$flag=if($target -eq 'PNG'){'-png'}else{'-jpeg'};& $script:PPM $flag '-r' '144' $src $pre 2>$null;if($LASTEXITCODE){throw 'Falha ao processar PDF.'};$i=1;foreach($x in Get-ChildItem $tmp -File|Sort-Object Name){$xext=if($target -eq 'PNG'){'.png'}else{'.jpg'};$out=Unique-Path (Join-Path $d "$b - pagina $i$xext");Move-Item $x.FullName $out;$i++};if($i -eq 1){throw 'Nenhuma pagina foi gerada.'}}finally{Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue};return}
  if($target -eq 'TXT'){if(!$script:TEXT){throw 'Poppler nao encontrado.'};$out=Unique-Path (Join-Path $d "$b.txt");& $script:TEXT '-layout' $src $out;if($LASTEXITCODE){throw 'Falha ao extrair texto.'};return}
  if($target -eq 'DOCX'){if(!$script:TEXT){throw 'Poppler nao encontrado.'};$tmp=Join-Path $env:TEMP ('SD_'+[guid]::NewGuid().ToString('N')+'.txt');& $script:TEXT '-layout' $src $tmp;if($LASTEXITCODE){throw 'Falha ao extrair texto.'};try{$made=Convert-LO $tmp 'docx' '.docx';$out=Unique-Path (Join-Path $d "$b.docx");Move-Item $made $out}finally{Remove-Item $tmp -Force -ErrorAction SilentlyContinue};return}
 }
 if($e -in @('.jpg','.jpeg','.png','.bmp','.gif','.tif','.tiff','.webp')){if(!$script:MAGICK){throw 'ImageMagick nao encontrado.'};$oe=if($target -eq 'JPEG'){'.jpg'}else{'.'+$target.ToLowerInvariant()};$out=Unique-Path (Join-Path $d "$b$oe");& $script:MAGICK $src $out;if($LASTEXITCODE){throw 'Falha ao converter imagem.'};return}
 if($target -eq 'PNG' -and $e -in @('.ppt','.pptx','.odp')){$pdf=Convert-LO $src 'pdf' '.pdf';try{if(!$script:PPM){throw 'Poppler nao encontrado.'};$pre=Join-Path $d ($b+' - slide');& $script:PPM '-png' '-r' '144' $pdf $pre;if($LASTEXITCODE){throw 'Falha ao gerar slides.'}}finally{Remove-Item $pdf -Force -ErrorAction SilentlyContinue};return}
 if($target -eq 'DOCX' -and $e -in @('.xls','.xlsx','.ods')){$html=Convert-LO $src 'html' '.html';try{Convert-LO $html 'docx' '.docx'|Out-Null}finally{Remove-Item $html -Force -ErrorAction SilentlyContinue};return}
 $map=@{'PDF'='pdf';'ODT'='odt';'TXT'='txt:Text';'HTML'='html';'CSV'='csv';'ODS'='ods';'XLSX'='xlsx';'DOCX'='docx';'ODP'='odp';'PPTX'='pptx'};Convert-LO $src $map[$target] ('.'+$target.ToLowerInvariant())|Out-Null
}
