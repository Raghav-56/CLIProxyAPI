# MSI-Raghav validation

Executed 2026-11-03 using Windows PowerShell `5.1.26100.9818`. All authored project changes are inside `desktop/rainmeter/`. No commit or push was made. No proxy binary, OAuth files, configuration, credentials, routing, or service was changed on Oracler. The only remote shell operation read the existing authorized management-key file over SSH into memory for DPAPI storage.

## Commands and results

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/Test.ps1
# 101 checks passed on PowerShell 5.1.26100.9818

powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/Install.ps1 -BaseUrl https://oracler.tail0f2859.ts.net:8443 -ImportExistingOraclerKey
# Installed helper: C:\Users\ragha\AppData\Local\CLIProxyAccounts
# Installed skin: C:\Users\ragha\AppData\Local\Programs\MementoMori\Skins\CLIProxyAccounts

powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/TestLifecycle.ps1
# PASS: hidden helper and singleton
# PASS: installed helper stopped
# PASS: hidden helper restarted and connected
# PASS: no default startup mutation

powershell.exe -NoProfile -ExecutionPolicy Bypass -File desktop/rainmeter/LiveCheck.ps1
# All four authorized endpoints returned 200. Shapes recorded below.

& "$env:LOCALAPPDATA\Programs\MementoMori\Rainmeter.exe" '!CommandMeasure' 'ReadSnapshot' 'SelfTest()' 'CLIProxyAccounts'
# Actual Rainmeter.log:
# CLIProxyAccounts Lua SelfTest PASS: sanitization, stopped helper, freshness and reset boundaries
```

The 101 checks cover parsing every PowerShell entrypoint, URL rejection, actual 5-hour and 30-day labels, observation-relative resets, stale/future/exhausted/reset-crossed/unknown data, exact five-minute boundary, malformed flags and numeric data, schema rejection, manual versus automatic display, unknown TTFT, transport allow-listing, identity masking, Rainmeter expansion character rejection, 50 complete atomic replacements, absence of temporary write leftovers, DPAPI round-trip, plaintext absence, protected directory and explicit key-file DACLs, real HTTP 401/403/302 rejection, and cancellation of an established stalled HTTP connection using the stop file.

The hidden-start integration check caught and fixed a real Windows lifecycle issue: a child process inherited another PowerShell edition's module path. Core now explicitly imports this runtime's built-in Microsoft.PowerShell.Security manifest. Atomic File.Replace uses PowerShell's NullString sentinel to pass a real null backup path. DACL updates use DirectoryInfo/FileInfo SetAccessControl, which avoid requesting SACL privileges. DPAPI text loading trims the file's trailing newline.

Actual uninstall was run and checked before reinstalling. It removed the marked skin, retained the exact key-file SHA-256 and MementoMori Meter.ini SHA-256, and left other skins active. The widget was reinstalled using its retained key and left running. Repeated installs and repeated launches were exercised. No Startup shortcut exists. The key file has two access rules, for the current user and SYSTEM, with inheritance disabled. The containing directory also has inheritance disabled.

## Redacted live response shapes

- `credentials`: `{files, observed_at}`, three credentials. Passive quota is `{observed_at, signals}`. Canonical signal names include `X-Codex-Allowed`, `X-Codex-Limit-Reached`, `X-Codex-Plan-Type` and both `X-Codex-Primary/Secondary-{Used-Percent,Window-Minutes,Reset-At,Reset-After-Seconds}`.
- `routing/codex-account`: `{applied,auth_id,home_enabled,mode,strategy}`. Manual mode, selected ID present, applied true.
- `observability/requests/recent`: `{capacity,host,requests,retention}`. Request fields include IDs, requested time, provider/account/model metadata, actual downstream/upstream transports, latency, nullable TTFT/status/token counts, success, and usage-known state. No field values or identities were retained in this report.
- `server/info`: `{architecture,hostname,os}`. Host values were not printed.

The installed helper produced fresh connected snapshots with the applied manual route, masked selection, duration-labelled passive windows, pool known/blocked/unknown counts and list, and a recent observed attempt with transport/timing. Connection and quota observation ages were separate. No sample fixture was installed as live data.

## Preservation and limitations

The original MementoMori layout remains active with `WindowX=1408`, `WindowY=144`, `AnchorX=100%`, `AnchorY=100%`, and `AlwaysOnTop=2`. Its Meter.ini SHA-256 remained `5981778C6375E57F1F08A223512C45C393AC7369C91790D41CC268A34710CA9D` through uninstall/reinstall. Rainmeter's normal configuration discovery refreshes active skins; it does not replace their files or layout.

Rainmeter's log confirms the skin loaded and its real Lua engine ran the checks without errors. The host's supported computer-use inventory lists ordinary app windows but does not expose the Rainmeter desktop skin window, so no screenshot or visual clipping assessment was possible. The console button was inspected in source and targets a fixed script with URL revalidation; it was not clicked to open a browser. Custom private DNS outside Tailscale's machine.tailnet.ts.net pattern is intentionally unsupported.

Raw HTTP content is processed transiently in memory and not saved. PowerShell immutable strings cannot provide guaranteed memory erasure. The helper remains running after the skin closes until explicitly stopped. No separate Windows login autostart entry is enabled by default. Loading the skin starts the helper, including when Rainmeter restores that active skin.

## Final parent review and verification

The parent retrieved and checked the original 14-file SHA-256 manifest, independently reran the 101-check suite on MSI-Raghav, and obtained a separate source review. Review found that the pool filter could include Codex API-key accounts. The final filter requires persistent OAuth credentials with valid ID, name, and auth index. A mixed-credential regression now excludes API keys, runtime credentials, missing account types, and malformed identities.

The selected line now includes the subscription plan when recognized. The attempt section includes input, output, and cached-input token counts. Tests distinguish observed zero tokens, missing individual counts, and entirely unknown usage.

The revised suite passed **105 checks** on Windows PowerShell `5.1.26100.9818`. The parent then reinstalled the reviewed revision using the retained DPAPI key and independently verified:

- Hidden helper launch, singleton behavior, stop, restart, and reconnection.
- No separate Startup-folder entry.
- HTTP 200 and the expected redacted response shapes for all four authorized GETs.
- Exact installed/source hashes for the six helper scripts, Accounts.ini, and Snapshot.lua.
- Live snapshot fields for the masked selected account, subscription plan, and tokens.
- A passing SelfTest entry from the actual Rainmeter Lua engine.
- The original MementoMori Meter.ini hash unchanged.

On Oracler, the existing server build passed with Go 1.26.10. Existing API, management, and routing tests passed:

```sh
go build -o /tmp/rainmeter-server-build-check ./cmd/server
go test ./internal/api ./internal/api/handlers/management ./sdk/cliproxy/auth
```

The toolchain was invoked from its installed module-cache path with a temporary writable build cache. Tests required loopback socket access outside the restricted sandbox. No Go source changed. Source review and secret-pattern checks passed. The final manifest describes the reviewed source, including these corrections. Screenshot and console-button browser verification remain unavailable as described above.

## Compact view and visibility shortcut

The widget now defaults to 304 by 246 logical pixels, with two quota bars,
reported window labels, reset countdowns, and pool status. Details expands to
420 pixels and reveals masked account identity and request diagnostics. Native
Ctrl+Alt+Q hides or restores the same Rainmeter window, preserving its view.
MementoMori retains Ctrl+Alt+M independently.

The Windows suite passed 121 checks after adding structured snapshot fields.
The compact Lua view tests cover percentages, 5-hour/weekly/30-day labels,
human-readable reset countdowns, stale/reset boundaries, automatic mode,
unavailable accounts, and expiration of availability in Details. Independent
review found the last two display-state issues; both were corrected with tests.

The Windows hotkey handler was compiled and installed using built-in .NET tools.
Native registration, singleton behavior, cancellation, key release, and restart
passed. Injected Ctrl+Alt+Q chords in compact and expanded views hid and restored
the same HWND while preserving the foreground window. Eight repeated keydowns
in one atomic input batch produced one toggle. Earlier separately injected
held-key tests were inconsistent, so the verified no-repeat result is limited
to the atomic input test.

The installed Rainmeter engine passed SelfTest and LayoutTest in compact,
expanded, and restored compact modes. The original MementoMori hotkey process
remained running. The final state is compact, with one helper and one quota
hotkey handler in the interactive session. No new Startup entry was added.
Full uninstall of the newly added hotkey was not exercised; its cancellation
and release paths were tested. Screenshot verification remains unavailable.

The parent's independent SSH run passed compilation and mock dispatch. Its
`-Live` stage correctly refused execution outside Rainmeter's interactive
session. The actual registration, input, and foreground results above came
from the Windows-side agent in the interactive session, not that SSH run.
The server build passed again after the redesign; no Go source changed.

## Quota data repair, 2026-11-03

This repair was performed directly in the user-requested MSI-Raghav thread.
The widget source directory was initially untracked. The repair commit includes
that existing owned widget and the scoped corrections described below. The
previous sections are historical execution records; their lack of a commit and
their passive-only data behavior describe the earlier revision.

### Reproduction and cause

The original screenshot was not supplied as a file and was not viewed. The first
live read had a fresh selected account and two observations older than five
minutes. Replaying those actual observations through `New-WidgetSnapshot` with
the clock 301 seconds after the latest observation reproduced connected manual
Plus, empty window labels/values, and three unknown accounts. No raw credential
response or OAuth material was written to disk or used in fixtures.

Server source in `conductor_codex_quota.go` confirms that its automatic sweep
requires soonest-reset, no manual auth ID, and Home disabled. The widget's passive
GETs therefore did not keep manual-mode observations alive during idle periods.
The existing maintained v8 Accounts-console quota read publishes canonical
observations independently of selection. The repair reuses that operation in
the existing helper poll, without server changes or another scheduler.

Live diagnosis also measured server HTTP Date 4.500, 4.968 and 4.626 seconds ahead
of local response completion. A selected credential had quota ages of -2.854,
-2.322 and -1.979 seconds. The old strict future check rejected those fresh
observations as stale. Clock handling now uses the credential response's server
timestamp paired with local request start. Individual quota observation times
still determine freshness; Lua deadlines are translated back to local time.

A deterministic held-reader fixture reproduced Windows sharing error 32 in
`File.Replace`. The original writer propagated it. The repaired writer retains
the last complete snapshot and lets the next existing poll retry after sharing
or lock violations. Other I/O errors still propagate. This is a reproduced
termination defect, not proof of the cause of the historical 8976-second stall.
No live network stall was observed or new network timeout introduced.

### Checks and installed results

- `Test.ps1`: 130 checks passed in Windows PowerShell 5.1.26100.9818. New checks
  exercise the real fixed quota POST, distinguish upstream failure from
  management success, and verify atomic publication after reader release.
- `TestQuotaRefresh.ps1`: 16 deterministic checks passed. The failing-before-fix
  cases covered idle manual-mode expiry and measured clock skew. Ownership,
  retry bounds, no routing mutation, fixed token-substituted GET, local deadline
  translation, stale observations and truly future observations are covered.
- Required `go build -o <temporary-output> ./cmd/server`: passed locally with
  Go 1.26.10 windows/amd64. The official archive checksum was verified against
  go.dev release metadata. No Go source or global Go configuration changed.
- `TestLiveData.ps1 -Polls 20`: twenty distinct real snapshots passed, from
  Written 1793717153 to 1793717556, a span of 403 seconds. Every snapshot had
  meaningful 300-minute and 10080-minute windows and `3 ready, 0 unknown`.
  Nonselected accounts renewed during the run, proving independence from
  inference traffic. The Go account correctly reported a 30-day primary window
  and no secondary window in the masked canonical live check.
- `TestLifecycle.ps1`: hidden launch/singleton, stop, restart with new meaningful
  quota snapshots, a held-reader collision, and same-process publication after
  reader release all passed. The test's first synchronous filesystem observer
  missed its event while the helper kept polling. A queued observer was verified
  against a local fixture, then the entire lifecycle test passed.
- Rainmeter's actual Lua engine passed SelfTest and compact LayoutTest.
  LiveTest reads actual meter text and shapes. After lifecycle recovery it logged
  `5-hour 20% / Resets 3h 43m / fill 24.8; Weekly 58% / Resets 6d 11h / fill 71.92;
  Pool: 3 ready`. A startup check initially raced the one-second Lua update;
  LiveTest now updates from the live snapshot before inspecting meters.
- Hotkey compile/mock checks passed, and a native registration probe confirmed
  Ctrl+Alt+Q remained occupied while its original handler stayed running.
  No key injection was performed in this repair.

The installed Core.ps1, Helper.ps1 and Snapshot.lua matched their source hashes.
The original key.dpapi, authority settings.json, quota hotkey executable and
MementoMori Meter.ini remained byte-identical. Original MementoMori and quota
hotkey process IDs remained unchanged. Final state had one helper, one quota
hotkey handler, one MementoMori hotkey handler and no Startup shortcut. A fresh
route read matched the preserved mode, masked selected ID, saved strategy and
applied state. A private rollback copy contains only the three changed code
files and a masked/hash-only preservation record.

Ordinary quota reads can restore a genuinely recovered quota-blocked credential
through existing server observation handling. No reset/redeem/cooldown-clear,
inference injection, queue consumption, account/configuration write, analytics
URL change or Oh-My-CPA service operation occurred.

Coordination reads and a coordination message to the original thread returned
`thread_not_found`; linked-environment discovery returned `capability_denied`.
No remote server mutation or deployment was attempted. All changes were local
owned widget files and documentation, plus authorized ordinary quota reads.

The supported Windows app and window inventories exposed no Rainmeter skin
window. Screenshots and visual clipping inspection remain unavailable. The
actual meter checks above establish populated runtime text and bar geometry;
they are not screenshot evidence.
