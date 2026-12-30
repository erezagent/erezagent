# compose-project.ps1 -- keep the Docker Compose project name of an installation fixed, so that renaming or moving
# the install folder never starts the stack on new, empty volumes.
#
# PowerShell counterpart to compose-project.sh and to compose_project.py in the web installer (same rules, same
# words; test_installer_compose_project.py keeps them in step).
#
# docker-compose.yml has no top-level `name:`. Without COMPOSE_PROJECT_NAME, Docker Compose names the project after
# the install folder (lower case, only a-z 0-9 _ -), and every volume is called <project>_<volume>.
#
# The rule:
#   - a NEW installation (no ErezAgent container and no ErezAgent data volumes on this Docker host, whatever the folder
#     is called and even with an .env left by an unfinished attempt) gets COMPOSE_PROJECT_NAME=erezagent; a name set
#     in the window is kept;
#   - an EXISTING installation keeps the name it uses today. The name is written into .env only when the key is
#     absent or blank, and it is always the name the installation already runs under: the project label of its
#     containers or the prefix of its data volumes;
#   - when the folder name and the data disagree (the folder was renamed or moved), nothing is written: the person
#     is told plainly and asked (interactive), or the script stops with the exact line to add (unattended).
#
# The chosen name is set as $env:COMPOSE_PROJECT_NAME for every `docker compose` call the script makes afterwards.
# known-env-keys.ps1 lists the key with a blank default: Docker Compose ignores a blank value, so reconciling keys
# before this runs never invents a name.
#
#   Invoke-ComposeProjectPin -Mode new|existing -Interactive <bool>    $true, or $false when a person must decide
#
# $script:ComposeProjectDockerRunner (a scriptblock taking the docker arguments, returning @{ ExitCode; Lines })
# is replaced by tests. Requires Write-Info / Write-Warn from the calling script.

# The product name the messages show (brand.env beside the installer; brand.ps1).
if (-not (Get-Variable -Name BrandLoaded -Scope Script -ErrorAction SilentlyContinue) -or -not $script:BrandLoaded) {
    if (Test-Path -LiteralPath (Join-Path $PSScriptRoot "brand.ps1") -PathType Leaf) { . (Join-Path $PSScriptRoot "brand.ps1") }
    elseif (-not $script:BrandName) { $script:BrandName = "ErezAgent"; $script:BrandShortName = "ErezAgent"; $script:BrandFile = "" }
}

$script:ComposeProjectDefaultName = "erezagent"
# The value the window had before any script set one (Docker Compose reads the environment before .env, so it
# was the effective name).
if (-not (Test-Path variable:script:ComposeProjectShellValue)) { $script:ComposeProjectShellValue = [string]$env:COMPOSE_PROJECT_NAME }
$script:ComposeProjectChosen = ""
$script:ComposeProjectProblem = ""
$script:ComposeProjectCandidate = ""
$script:ComposeProjectFresh = $false

$script:ComposeProjectDockerRunner = {
    param([string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        $lines = @(& docker @Arguments 2>$null)
        return @{ ExitCode = $LASTEXITCODE; Lines = $lines }
    } catch {
        return @{ ExitCode = 1; Lines = @() }
    } finally {
        $ErrorActionPreference = $previous
    }
}

# Docker Compose's own rule for a derived name: lower case, keep only a-z 0-9 _ -, then drop leading _ and -.
function ConvertTo-ComposeProjectName {
    param([string]$Name)

    $lower = ([string]$Name).ToLowerInvariant()
    $kept = -join ([regex]::Matches($lower, '[a-z0-9_-]') | ForEach-Object { $_.Value })
    return $kept.TrimStart('_', '-')
}

function Get-ComposeProjectFolderName {
    param([string]$Dir = "")

    if (-not $Dir) { $Dir = (Get-Location).Path }
    return (ConvertTo-ComposeProjectName -Name (Split-Path -Leaf $Dir.TrimEnd('\', '/')))
}

# The non-blank COMPOSE_PROJECT_NAME of .env (the last line wins, as for Docker Compose), or "".
function Get-ComposeProjectEnvValue {
    param([string]$EnvFile = ".env")

    if (-not (Test-Path -LiteralPath $EnvFile)) { return "" }
    $line = Select-String -LiteralPath $EnvFile -Pattern '^COMPOSE_PROJECT_NAME=' | Select-Object -Last 1
    if (-not $line) { return "" }
    return (($line.Line -replace '^COMPOSE_PROJECT_NAME=', '') -replace '["''\s]', '')
}

# The project an existing ErezAgent container was created by (its com.docker.compose.project label), or "".
function Get-ComposeProjectContainerLabel {
    foreach ($name in @("erezagent_db", "erezagent_api", "erezagent_worker")) {
        $result = & $script:ComposeProjectDockerRunner @("ps", "-a", "--filter", "name=^$name`$", "--format", '{{.Label "com.docker.compose.project"}}')
        if ($result.ExitCode -eq 0) {
            # "$(...)" and not [string](...): casting an empty pipeline gives $null, and .Trim() on it would stop the script.
            $label = "$(@($result.Lines) | Select-Object -First 1)".Trim()
            if ($label) { return $label }
        }
    }
    return ""
}

# Every project name with a set of ErezAgent data volumes on this Docker host (<p>_pgdata together with
# <p>_licensedata or <p>_vaultdata, so another application's "pgdata" volume is not mistaken for ours).
function Get-ComposeProjectDataProjects {
    $result = & $script:ComposeProjectDockerRunner @("volume", "ls", "-q")
    if ($result.ExitCode -ne 0) { return @() }
    $volumes = @($result.Lines | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ })
    $projects = New-Object System.Collections.Generic.List[string]
    foreach ($volume in $volumes) {
        if ($volume -match '^(.+)_pgdata$') {
            $project = $Matches[1]
            if (($volumes -contains "${project}_licensedata") -or ($volumes -contains "${project}_vaultdata")) { $projects.Add($project) }
        }
    }
    return $projects.ToArray()
}

# True when the ErezAgent database volume of that project exists (the installation holds data).
function Test-ComposeProjectHasData {
    param([string]$Project)

    if (-not $Project) { return $false }
    $result = & $script:ComposeProjectDockerRunner @("volume", "ls", "-q")
    if ($result.ExitCode -ne 0) { return $false }
    return (@($result.Lines | ForEach-Object { ([string]$_).Trim() }) -contains "${Project}_pgdata")
}

# True only when Docker answered and no database volume of this installation is there (a first installation): the
# project's own <project>_pgdata, or when the project is not known yet, any *_pgdata volume. A volume that exists, or any
# doubt (Docker not answering), is false. Test mode is only ever switched on by an installer for a first installation:
# an installation that holds data may have its AI keys in the application.
function Test-ComposeProjectIsFresh {
    param([string]$Project = "")

    $result = & $script:ComposeProjectDockerRunner @("volume", "ls", "-q")
    if ($result.ExitCode -ne 0) { return $false }
    $volumes = @($result.Lines | ForEach-Object { ([string]$_).Trim() } | Where-Object { $_ })
    if ($Project) { return ($volumes -notcontains "${Project}_pgdata") }
    return (@($volumes | Where-Object { $_ -like '*_pgdata' }).Count -eq 0)
}

# The decision (pure). Mode new|existing. Returns @{ Chosen; Problem; Candidate }: Chosen set when the name is
# clear, Problem (and Candidate, the project that holds the data) when a person has to decide.
function Get-ComposeProjectVerdict {
    param(
        [string]$Mode = "existing",
        [string]$Derived = "",
        [string]$Label = "",
        [string[]]$DataProjects = @(),
        [bool]$Explicit = $false
    )

    if (-not $Derived) { $Derived = $script:ComposeProjectDefaultName }
    $datasets = @($DataProjects | Where-Object { $_ })
    if ($datasets -contains $Derived) { return @{ Chosen = $Derived; Problem = ""; Candidate = ""; Fresh = $false } }
    if (-not $Label -and $datasets.Count -eq 0) {
        # A new installation: nothing has to stay attached, so the folder name (a release zip unpacks into
        # ErezAgent-Deploy-main) does not matter; a name set in the window (Explicit) is kept.
        $name = if ($Explicit) { $Derived } else { $script:ComposeProjectDefaultName }
        return @{ Chosen = $name; Problem = ""; Candidate = ""; Fresh = $true }
    }
    if ($Label -and $Label -eq $Derived) { return @{ Chosen = $Derived; Problem = ""; Candidate = ""; Fresh = $false } }
    $candidate = ""
    if ($Label) { $candidate = $Label } elseif ($datasets.Count -eq 1) { $candidate = $datasets[0] }
    if ($candidate) {
        $problem = "$($script:BrandName) data on this computer belongs to the Docker project '$candidate', but this folder's name would make Docker use '$Derived', which has no $($script:BrandName) data. This happens when the install folder was renamed or moved. If '$Derived' were used, $($script:BrandName) would start empty (your data stays where it is, untouched)."
    } else {
        $problem = "This computer holds $($script:BrandName) data under more than one Docker project name ($($datasets -join ' ')), and none of them matches this folder ('$Derived'). Which one belongs to this installation cannot be decided automatically."
    }
    return @{ Chosen = ""; Problem = $problem; Candidate = $candidate; Fresh = $false }
}

function Resolve-ComposeProjectName {
    param([string]$Mode = "existing")

    $script:ComposeProjectChosen = ""
    $script:ComposeProjectProblem = ""
    $script:ComposeProjectCandidate = ""
    $script:ComposeProjectFresh = $false
    $fromEnv = Get-ComposeProjectEnvValue -EnvFile ".env"
    if ($Mode -ne "new" -and $fromEnv) {
        $script:ComposeProjectChosen = $fromEnv
        return $true
    }
    $derived = $script:ComposeProjectShellValue
    if (-not $derived) { $derived = Get-ComposeProjectFolderName }
    $verdict = Get-ComposeProjectVerdict -Mode $Mode -Derived $derived -Label (Get-ComposeProjectContainerLabel) -DataProjects (Get-ComposeProjectDataProjects) -Explicit ([bool]$script:ComposeProjectShellValue)
    $script:ComposeProjectChosen = $verdict.Chosen
    $script:ComposeProjectProblem = $verdict.Problem
    $script:ComposeProjectCandidate = $verdict.Candidate
    $script:ComposeProjectFresh = [bool]$verdict.Fresh
    return [bool]$verdict.Chosen
}

# Another ErezAgent installation on this Docker engine. The containers have fixed names (erezagent_*), so one engine
# holds one installation: an erezagent_* container whose Docker project is not $Project is a conflict (a stopped one
# too), and so are data volumes of another project when $Project has no data and no container of its own. An
# installation run again over its own project finds nothing. A Docker that cannot be asked finds nothing.
# Returns @{ Containers; Projects; Folder; Volumes; Found }.
function Find-ComposeProjectForeign {
    param([string]$Project)

    $found = @{ Containers = @(); Projects = @(); Folder = ""; Volumes = @(); Found = $false }
    if (-not $Project) { return $found }
    $format = '{{.Names}}|{{.Label "com.docker.compose.project"}}|{{.Label "com.docker.compose.project.working_dir"}}'
    $result = & $script:ComposeProjectDockerRunner @("ps", "-a", "--filter", "name=^erezagent_", "--format", $format)
    $ownContainer = $false
    if ($result.ExitCode -eq 0) {
        foreach ($line in @($result.Lines)) {
            $parts = ([string]$line).Trim().Split('|', 3)
            $name = $parts[0].Trim()
            if (-not $name) { continue }
            $label = if ($parts.Count -gt 1) { $parts[1].Trim() } else { "" }
            $folder = if ($parts.Count -gt 2) { $parts[2].Trim() } else { "" }
            if ($label -eq $Project) { $ownContainer = $true; continue }
            $found.Containers += $name
            if ($label -and ($found.Projects -notcontains $label)) { $found.Projects += $label }
            if ($folder -and -not $found.Folder) { $found.Folder = $folder }
        }
    }
    if (-not $ownContainer -and -not (Test-ComposeProjectHasData -Project $Project)) {
        $found.Volumes = @(Get-ComposeProjectDataProjects | Where-Object { $_ -ne $Project -and ($found.Projects -notcontains $_) })
    }
    $found.Found = ($found.Containers.Count -gt 0) -or ($found.Volumes.Count -gt 0)
    return $found
}

# Stops before anything is changed when another ErezAgent installation is on this Docker engine: prints what was
# found, why one engine cannot hold two, and the choices. Returns $false when the script must stop.
function Test-ComposeProjectNoForeign {
    param([string]$Project)

    $found = Find-ComposeProjectForeign -Project $Project
    if (-not $found.Found) { return $true }
    $what = @()
    if ($found.Containers.Count -gt 0) {
        $text = "the containers $($found.Containers -join ', ')"
        if ($found.Projects.Count -gt 0) { $text += " (Docker project $(($found.Projects | ForEach-Object { "'$_'" }) -join ', '))" }
        $what += $text
    }
    if ($found.Volumes.Count -gt 0) {
        $what += "the $($script:BrandName) data of the Docker project $(($found.Volumes | ForEach-Object { "'$_'" }) -join ', ')"
    }
    $where = ""
    $atChoice = ""
    if ($found.Folder) {
        $where = " in the folder $($found.Folder)"
        $atChoice = " ($($found.Folder))"
    }
    Write-Warn "Another $($script:BrandName) installation is already on this Docker engine: $($what -join ' and ')$where."
    Write-Warn "One Docker engine holds one $($script:BrandName) installation, because its containers have fixed names, so this installation (Docker project '$Project') cannot be started next to it. Nothing was changed."
    Write-Warn "Choose one: (1) run the installer from the folder of the existing installation$atChoice; (2) remove the existing installation first: in its folder run 'docker compose down' and, only if you no longer need its data, remove its volumes ('docker volume ls' lists them); or (3) install on another computer or another Docker engine."
    return $false
}

# Writes COMPOSE_PROJECT_NAME=<name> into .env when the key is absent or blank (never replaces a value) and sets it
# for this process.
function Set-ComposeProjectRecord {
    param([Parameter(Mandatory = $true)][string]$Name)

    if ((Test-Path -LiteralPath ".env") -and -not (Get-ComposeProjectEnvValue -EnvFile ".env")) {
        $path = (Resolve-Path -LiteralPath ".env").ProviderPath
        $text = [System.IO.File]::ReadAllText($path)
        $eol = if ($text.Contains("`r`n")) { "`r`n" } else { "`n" }
        if ($text -match '(?m)^COMPOSE_PROJECT_NAME=') {
            $text = [regex]::Replace($text, '(?m)^COMPOSE_PROJECT_NAME=[^\r\n]*', { param($m) "COMPOSE_PROJECT_NAME=$Name" })
        } else {
            $lead = if ($text -and -not $text.EndsWith("`n")) { $eol } else { "" }
            $text = $text + $lead + "COMPOSE_PROJECT_NAME=$Name" + $eol
        }
        [System.IO.File]::WriteAllText($path, $text, (New-Object System.Text.UTF8Encoding($false)))
        if ($script:ComposeProjectFresh) {
            Write-Info "New installation: the Docker project name is $Name (recorded in .env as COMPOSE_PROJECT_NAME=$Name)."
        } else {
            Write-Info "Docker project name recorded in .env: COMPOSE_PROJECT_NAME=$Name (the name this installation already uses; it keeps your data attached if this folder is ever renamed or moved)."
        }
    }
    $folder = Get-ComposeProjectFolderName
    if (-not $script:ComposeProjectFresh -and $folder -and $folder -ne $Name) {
        Write-Info "This folder's name would give the Docker project name '$folder'; this installation keeps using '$Name'."
    }
    $env:COMPOSE_PROJECT_NAME = $Name
}

# The one call the scripts make. Mode new: install.ps1 is about to write a new .env (the name then goes into the
# template). Returns $false (with the problem printed) when a person has to decide and the script must stop
# before changing anything.
function Invoke-ComposeProjectPin {
    param(
        [ValidateSet("new", "existing")][string]$Mode = "existing",
        [bool]$Interactive = $false
    )

    $fromEnv = Get-ComposeProjectEnvValue -EnvFile ".env"
    if ($Mode -ne "new" -and $fromEnv) {
        if ($script:ComposeProjectShellValue -and $script:ComposeProjectShellValue -ne $fromEnv) {
            Write-Warn "This window sets COMPOSE_PROJECT_NAME=$($script:ComposeProjectShellValue), but this installation's .env names '$fromEnv'. The scripts use '$fromEnv'."
        }
        $script:ComposeProjectChosen = $fromEnv
        $env:COMPOSE_PROJECT_NAME = $fromEnv
        return $true
    }
    if (Resolve-ComposeProjectName -Mode $Mode) {
        if ($Mode -eq "new") {
            $env:COMPOSE_PROJECT_NAME = $script:ComposeProjectChosen
            return $true
        }
        Set-ComposeProjectRecord -Name $script:ComposeProjectChosen
        return $true
    }
    Write-Warn $script:ComposeProjectProblem
    if ($Interactive -and $script:ComposeProjectCandidate) {
        $answer = Read-Host "  Use the existing data (records COMPOSE_PROJECT_NAME=$($script:ComposeProjectCandidate) in .env)? [y/N]"
        if ($answer -match '^(y|yes)$') {
            $script:ComposeProjectChosen = $script:ComposeProjectCandidate
            if ($Mode -eq "new") {
                $env:COMPOSE_PROJECT_NAME = $script:ComposeProjectChosen
                return $true
            }
            Set-ComposeProjectRecord -Name $script:ComposeProjectChosen
            return $true
        }
    }
    if ($script:ComposeProjectCandidate) {
        Write-Warn "Nothing was changed. To keep using your existing data, add this line to .env and run the same command again:  COMPOSE_PROJECT_NAME=$($script:ComposeProjectCandidate)"
        Write-Warn "To use this folder as a separate installation instead, first remove the existing one from this Docker engine (one engine holds one $($script:BrandName) installation, because its containers have fixed names), then add:  COMPOSE_PROJECT_NAME=$(Get-ComposeProjectFolderName)"
    } else {
        Write-Warn "Nothing was changed. Add the line COMPOSE_PROJECT_NAME=<name> for this installation's data to .env, then run the same command again."
    }
    return $false
}
