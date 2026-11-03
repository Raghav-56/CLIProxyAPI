# Rainmeter quota widget

The maintained Windows widget lives in [`desktop/rainmeter`](../desktop/rainmeter/README.md). It reads the custom proxy's v8 management API through the installed private authority and DPAPI-protected management key. The independent Oh-My-CPA history collector is not a quota source.

## Quota unknown diagnosis

Three distinct failures were reproduced during the MSI-Raghav repair:

- Manual selection disables the server sweep in `automaticCodexQuotaEnabled`, including when the saved strategy is `soonest-reset`. Reading `/credentials` does not fetch upstream quota. Without traffic or an explicit read, credential observations expire after five minutes while the widget still reports a fresh connection.
- The remote server clock was approximately five seconds ahead of the PC. Comparing new server observations directly against Windows time rejected them as future-dated and blanked the selected account's bars during active traffic.
- Holding a Windows reader without delete sharing caused `File.Replace` to throw error 32. The original writer propagated this exception and could terminate the helper. This reproduces a recovery defect but does not establish the cause of the previously reported 8976-second stall.

The helper now uses the existing poll to issue bounded ordinary quota reads when needed. It posts the same fixed GET request as the Accounts console through `/v8/management/requests/api-call`; OAuth substitution and canonical observation publication remain server-owned. It then rereads credentials. No inference, account selection, routing/configuration write, usage-queue drain, reset, redeem or cooldown-clear operation is involved. A successful read may restore an actually recovered credential's quota eligibility through the server's existing observation handler.

The response-level server time is a clock reference, not a quota observation. The local request start anchors elapsed time conservatively, including transit time. Each credential's own `quota.observed_at` still determines freshness. Lua receives reset and expiry deadlines translated to Windows time. Future observations relative to the server remain invalid.

Sharing/lock violations preserve the last complete snapshot and allow the next poll to retry. No network timeout or duplicate scheduler was added. Stop cancels an in-flight management request; refreshing the skin or running the installed `Start.ps1` restarts polling. An authorization refusal still stops until explicit restart.

## Verification

Run in Windows PowerShell from the repository:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/Test.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/TestQuotaRefresh.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/TestLiveData.ps1 -Polls 20
powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/TestLifecycle.ps1
```

The live checks read only masked installed snapshots and invoke Rainmeter's `LiveTest()`. That function inspects actual quota label/value/countdown meters, bar shape widths and panel bounds. A connected flag alone cannot pass. These checks require a manual account with two reported windows; a Go account can legitimately report only its 30-day window.

See [`VALIDATION.md`](../desktop/rainmeter/VALIDATION.md) for recorded evidence and the screenshot-access limitation. No original user screenshot was available to inspect in this repair thread.
