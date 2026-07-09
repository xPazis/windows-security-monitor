$SmtpServer = "smtp.gmail.com"
$Port       = 587
$From       = "your-email@gmail.com"
$To         = "your-email@gmail.com"

$EncryptedPassword = Get-Content "C:\Users\YOUR_WINDOWS_USER\Desktop\password.txt"
$SecurePassword    = ConvertTo-SecureString $EncryptedPassword
$Credential        = New-Object System.Management.Automation.PSCredential ($From, $SecurePassword)

$events = Get-WinEvent -LogName "Security" -FilterXPath "*[System[EventID=4625 and TimeCreated[timediff(@SystemTime) <= 3600000]]]" -ErrorAction SilentlyContinue

if ($null -eq $events -or $events.Count -eq 0) {
    Write-Host "No failed logins found in the last 60 minutes."
    Exit
}

$emailBody = "The following failed login attempts were detected on your system:`n`n"

foreach ($event in $events) {
    $eventXML = [xml]$event.ToXml()
    
    $user = ($eventXML.Event.EventData.Data | Where-Object {$_.Name -eq "TargetUserName"}).'#text'
    if ($user -eq "-" -or [string]::IsNullOrEmpty($user)) {
        $user = ($eventXML.Event.EventData.Data | Where-Object {$_.Name -eq "SubjectUserName"}).'#text'
    }
    
    $ip = ($eventXML.Event.EventData.Data | Where-Object {$_.Name -eq "IpAddress"}).'#text'
    $time = $event.TimeCreated

    $emailBody += "Timestamp : $time`n"
    $emailBody += "Username  : $user`n"
    $emailBody += "IP Address: $ip`n"
    $emailBody += "------------------------------------`n`n"
}

Write-Host "Sending native email..." -ForegroundColor Cyan
try {
    $smtp = New-Object Net.Mail.SmtpClient($SmtpServer, $Port)
    $smtp.EnableSsl = $true
    # ΔΙΟΡΘΩΣΗ: Περνάμε το σωστό $Credential
    $smtp.Credentials = $Credential        
    $smtp.Send($From, $To, "WINDOWS SECURITY ALERT", $emailBody)
    Write-Host "Success! Email sent directly through your provider." -ForegroundColor Green
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
}