# Read only the installed, masked snapshot. Never install fixture data.
param([ValidateRange(1,40)][int]$Polls=4, [long]$AfterWritten=0)
$ErrorActionPreference='Stop'
$root=Join-Path $env:LOCALAPPDATA 'CLIProxyAccounts'
$settings=Get-Content -Raw -LiteralPath (Join-Path $root 'settings.json') | ConvertFrom-Json
$lastWritten=$AfterWritten
for ($poll=1; $poll -le $Polls; $poll++) {
    $deadline=[DateTimeOffset]::UtcNow.AddSeconds(60)
    do {
        $values=@{}
        $lines=@()
        try { $lines=[IO.File]::ReadAllLines((Join-Path $root 'snapshot.ini')) }
        catch [IO.IOException] { if (($_.Exception.HResult -band 65535) -notin @(32,33)) { throw } }
        foreach ($line in $lines) {
            if ($line -match '^([A-Za-z]+)=([a-zA-Z0-9 .,:_()/+\-]*)$') { $values[$Matches[1]]=$Matches[2] }
        }
        $now=[DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        if ([long]$values.Written -gt $lastWritten -and $now-[long]$values.Written -le 35 -and $values.Connection -eq 'Connected') { break }
        if ([DateTimeOffset]::UtcNow -ge $deadline) { throw 'Helper did not advance to a fresh connected snapshot' }
        [Threading.Thread]::Sleep(100)
    } while ($true)
    if ($values.RoutingMode -ne 'manual' -or $values.RoutingApplied -ne '1' -or $values.SelectedState -notin @('available','exhausted') -or $values.SelectedQuotaState -notin @('available','exhausted') -or
        [long]$values.SelectedUntil -le $now -or !$values.PrimaryDuration -or !$values.SecondaryDuration -or
        $values.PrimaryRemaining -eq '' -or $values.SecondaryRemaining -eq '') { throw 'Live manual account lacks meaningful fresh quota windows' }
    $lastWritten=[long]$values.Written
    [pscustomobject]@{Poll=$poll;Written=$lastWritten;Plan=$values.SelectedPlan;State=$values.SelectedQuotaState;Observation=$values.Observation;
        PrimaryMinutes=$values.PrimaryDuration;PrimaryRemaining=$values.PrimaryRemaining;SecondaryMinutes=$values.SecondaryDuration;SecondaryRemaining=$values.SecondaryRemaining;
        Ready=$values.PoolAvailable;Blocked=$values.PoolBlocked;Unknown=$values.PoolUnknown} | ConvertTo-Json -Compress
    & (Join-Path $settings.RainmeterDirectory 'Rainmeter.exe') '!CommandMeasure' 'ReadSnapshot' 'LiveTest()' 'CLIProxyAccounts'
}
Write-Output "PASS: $Polls distinct live quota snapshots; inspect Rainmeter.log for LiveTest results"
