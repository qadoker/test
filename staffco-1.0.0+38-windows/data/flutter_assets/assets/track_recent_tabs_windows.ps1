param(
    [string]$outputFile = "C:\temp\recent_tabs.txt"
)

# Function to get Edge recent tabs
function Get-EdgeTabs {
    $sessionPath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\Sessions"
    $dbPath = "$env:LOCALAPPDATA\Microsoft\Edge\User Data\Default\History"
    $dbCopy = "C:\temp\edge_history_copy"
    if (Test-Path $sessionPath) {
        Write-Host "Edge session path: $sessionPath"
    } else {
        Write-Host "Edge session path not found at $sessionPath"
    }
    if (Test-Path $dbPath) {
        Copy-Item $dbPath $dbCopy
        $query = "SELECT url, title, last_visit_time FROM urls ORDER BY last_visit_time DESC LIMIT 10"
        $edgeTabs = & sqlite3.exe -json $dbCopy $query
        Remove-Item $dbCopy
        return $edgeTabs
    } else {
        return '[]'
    }
}

# Function to get Chrome recent tabs
function Get-ChromeTabs {
    $sessionPath = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\Sessions"
    $dbPath = "$env:LOCALAPPDATA\Google\Chrome\User Data\Default\History"
    $dbCopy = "C:\temp\chrome_history_copy"
    if (Test-Path $sessionPath) {
        Write-Host "Chrome session path: $sessionPath"
    } else {
        Write-Host "Chrome session path not found at $sessionPath"
    }
    if (Test-Path $dbPath) {
        Copy-Item $dbPath $dbCopy
        $query = "SELECT url, title, last_visit_time FROM urls ORDER BY last_visit_time DESC LIMIT 10"
        $chromeTabs = & sqlite3.exe -json $dbCopy $query
        Remove-Item $dbCopy
        return $chromeTabs
    } else {
        return '[]'
    }
}

# Capture recent tabs and save to file
$tabs = @{
    chrome = (Get-ChromeTabs)
    edge = (Get-EdgeTabs)
}
$tabs | ConvertTo-Json -Compress | Set-Content $outputFile

# Output the content of the text file
Get-Content $outputFile
