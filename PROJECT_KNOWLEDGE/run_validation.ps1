$ErrorActionPreference = 'Stop'
$root = 'C:/KAIXIN/the-dark-bite'
$base = Join-Path $root 'PROJECT_KNOWLEDGE/_validation'
$copy = Join-Path $base 'project'
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
if(!(Test-Path $copy)){
    New-Item -ItemType Directory -Path $copy -Force | Out-Null
    foreach($name in @('project.godot','scripts','scenes','assets','tests')){Copy-Item -LiteralPath (Join-Path $root $name) -Destination $copy -Recurse}
}
$utf8=[Text.UTF8Encoding]::new($false)
$gateway=Join-Path $copy 'scripts/core/input_gateway.gd'
$body=[IO.File]::ReadAllText($gateway)
if(!$body.Contains('@export var start_live := true') -and !$body.Contains('@export var start_live := false')){throw 'Unexpected gateway source; safety assumption invalid'}
[IO.File]::WriteAllText($gateway,$body.Replace('@export var start_live := true','@export var start_live := false'),$utf8)
$pose=Join-Path $copy 'scripts/input/pose_receiver.gd'
$body=[IO.File]::ReadAllText($pose)
if(!$body.Contains('@export var port: int = 5055') -and !$body.Contains('@export var port: int = 0')){throw 'Unexpected UDP source; safety assumption invalid'}
[IO.File]::WriteAllText($pose,$body.Replace('@export var port: int = 5055','@export var port: int = 0'),$utf8)
foreach($name in @('APPDATA','LOCALAPPDATA','TEMP','TMP')){
    $dir=Join-Path $base $name
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    [Environment]::SetEnvironmentVariable($name,$dir,'Process')
}
$script:results=@()
if(Test-Path (Join-Path $base 'results.json')){
    $script:results=@(Get-Content (Join-Path $base 'results.json') -Raw | ConvertFrom-Json)
}
function CheckGodot($label,$arguments){
    $start=Get-Date
    $log=Join-Path $base "$label.log"
    $allArgs=@('--headless','--path',$copy,'--log-file',$log)+$arguments
    $ErrorActionPreference='Continue'
    $output=& $godot @allArgs 2>&1
    $code=$LASTEXITCODE
    $ErrorActionPreference='Stop'
    [IO.File]::WriteAllText((Join-Path $base "$label.stdout.txt"),($output -join "`n"),$utf8)
    $script:results += [pscustomobject]@{label=$label;command="& '$godot' " + (($allArgs | ForEach-Object {"'$_'"}) -join ' ');exit_code=$code;seconds=((Get-Date)-$start).TotalSeconds;log=$log;errors=@($output | Where-Object {"$_" -match 'ERROR|SCRIPT ERROR|WARNING|FAIL|J01|checks|assertion|passed'})}
    [IO.File]::WriteAllText((Join-Path $base 'results.json'),(ConvertTo-Json -InputObject @($script:results) -Depth 5),$utf8)
    Write-Output "$label exit=$code seconds=$([math]::Round(((Get-Date)-$start).TotalSeconds,2))"
    foreach($line in $script:results[-1].errors){Write-Output "$line"}
}
if(!($script:results | Where-Object {$_.label -eq 'import' -and $_.exit_code -eq 0})){
    CheckGodot 'import' @('--editor','--import')
}
if($script:results[-1].exit_code -ne 0){exit 1}
CheckGodot 'main' @('--quit-after','12')
CheckGodot 'territory' @('res://scenes/tests/jaguar_territory_test.tscn','--quit-after','600','--','--verify-territory')
[IO.File]::WriteAllText((Join-Path $base 'ISOLATION.txt'),"Only copied InputGateway.start_live=false and PoseReceiver.port=0 differ. No bridge or .venv copied. No production source changed. APPDATA/LOCALAPPDATA/TEMP/TMP and logs isolated. This verifies copied keyboard startup and J01, not original live mode or hardware.",$utf8)
