#Requires -Version 7.0
# ======================================================================
#  PowerShell-Profil (pwsh 7)
#  Prompt : Oh My Posh  ->  ~/.config/oh-my-posh/lukas.omp.json
#  Backup des alten Profils: Microsoft.PowerShell_profile.ps1.bak-2026-11-28
# ======================================================================

# --- Konsole auf UTF-8, damit Nerd-Font-Glyphen korrekt ankommen -------
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# --- Git-Tab-Completion ------------------------------------------------
# posh-git kostet beim Start ~400 ms, wird aber nur fuer die Completion
# gebraucht - den Git-Status im Prompt liest Oh My Posh selbst. Deshalb
# erst beim ersten "git <Tab>" laden; danach registriert posh-git seinen
# eigenen Completer und uebernimmt.
Register-ArgumentCompleter -Native -CommandName git -ScriptBlock {
    param($wordToComplete, $commandAst, $cursorPosition)
    Import-Module posh-git -ErrorAction SilentlyContinue
    if (Get-Command Expand-GitCommand -ErrorAction SilentlyContinue) {
        Expand-GitCommand $commandAst.ToString()
    }
}

# --- Prompt ------------------------------------------------------------
$OmpConfig = Join-Path $HOME '.config' 'oh-my-posh' 'lukas.omp.json'
if ((Get-Command oh-my-posh -ErrorAction SilentlyContinue) -and (Test-Path $OmpConfig)) {
    oh-my-posh init pwsh --config $OmpConfig | Invoke-Expression

    # Hinweis: "Enable-PoshStreaming" (Hintergrund-Daemon) spart zwar ~100 ms
    # pro Prompt, hat hier aber am 28.11.2026 einen eingefrorenen Prompt
    # verursacht - Pfad und Uhrzeit blieben nach einem "cd" stehen. Deshalb
    # bewusst aus: der Prompt wird bei jedem Mal frisch gerendert.
}

# --- PSReadLine: History, Inline-Vorschlaege, Navigation ---------------
# Nur in einer echten Konsole: bei umgeleiteter Ausgabe (pwsh -Command in
# Skripten, CI) wirft PSReadLine sonst Fehler.
if (-not [Console]::IsOutputRedirected) {
    Set-PSReadLineOption -EditMode Windows
    Set-PSReadLineOption -PredictionSource HistoryAndPlugin
    Set-PSReadLineOption -PredictionViewStyle ListView
    Set-PSReadLineOption -HistorySearchCursorMovesToEnd
    Set-PSReadLineOption -MaximumHistoryCount 20000

    # Farben passend zum Prompt-Theme (Catppuccin Mocha)
    Set-PSReadLineOption -Colors @{
        Command          = '#89b4fa'
        Parameter        = '#b4befe'
        Operator         = '#94e2d5'
        Variable         = '#f9e2af'
        String           = '#a6e3a1'
        Number           = '#fab387'
        Member           = '#89dceb'
        Type             = '#cba6f7'
        Comment          = '#9399b2'
        Error            = '#f38ba8'
        InlinePrediction = '#6c7086'
    }

    # Pfeiltasten filtern die History nach dem bereits getippten Praefix
    Set-PSReadLineKeyHandler -Key UpArrow   -Function HistorySearchBackward
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    # Tab zeigt ein Auswahlmenue statt stumpf durchzurotieren
    Set-PSReadLineKeyHandler -Key Tab       -Function MenuComplete
    # Ctrl+f uebernimmt den Inline-Vorschlag wortweise
    Set-PSReadLineKeyHandler -Key Ctrl+f    -Function ForwardWord
}

# --- Ordner in Get-ChildItem hervorheben -------------------------------
$PSStyle.FileInfo.Directory = "`e[1;38;2;137;180;250m"

# --- Komfort-Funktionen ------------------------------------------------
function ll    { Get-ChildItem -Force @args }
function ..    { Set-Location .. }
function ...   { Set-Location ../.. }
function repos {
    if ($IsWindows) { Set-Location 'H:\gitrepo' }
    else            { Set-Location (Join-Path $HOME 'git') }
}

function gs    { git status --short --branch }
function gd    { git diff @args }
function glog  { git log --oneline --graph --decorate -20 @args }

function which {
    param([Parameter(Mandatory)][string]$Name)
    (Get-Command $Name -ErrorAction SilentlyContinue).Source
}

function mkcd {
    param([Parameter(Mandatory)][string]$Path)
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
    Set-Location -LiteralPath $Path
}
