param (
	# source directory
    [Parameter(Mandatory=$true)]
    [string]$Source,

	# destination directory
    [Parameter(Mandatory=$true)]
    [string]$Destination,

	# optionally override the directory to put the log file
    [Parameter(Mandatory=$false)]
    [string]$LogDestination,

	# optionally override hostname. This parameter is purely for semantics in logging and error messages
	[Parameter(Mandatory=$false)]
    [string]$Hostname = [System.Environment]::MachineName
)

# resolve default log location
if (-not $LogDestination) { $LogDestination = "C:\BackupUtility\$Hostname" }
if (-not ($LogDestination -match '^[A-Z]:\\$')) { New-Item -Path $LogDestination -ItemType Directory -Force | Out-Null }

# construct log file name
$taskname = "BackupUtility"
$timestamp = (Get-Date).ToString('yyyy-MM-dd-HH-mm-ss')
$logFile = "$LogDestination\$hostname-backup-$timestamp.log"

# ensure destination directory exists, if it's not a drive letter root
if (-not ($Destination -match '^[A-Z]:\\$')) { New-Item -Path $Destination -ItemType Directory -Force | Out-Null }

# perform robocopy
robocopy $Source $Destination /MIR /NP /MT:8 /COPY:DAT /R:3 /W:5 /LOG:$logFile
$exitCode = $LASTEXITCODE

# check exit code and report errors. exit codes < 8 are warnings / info 
if ($exitCode -ge 8) {
	Add-Type -AssemblyName PresentationFramework
	[System.Windows.MessageBox]::Show("Backup of '$hostname' Failed! (Exit Code $exitCode)`n`nSource:'$Source'`nDestination:'$Destination'`n`nSee log: '$logFile'", "$taskname")
}
Add-Content -Path $logFile "Process exited with exit code '$exitCode'"
