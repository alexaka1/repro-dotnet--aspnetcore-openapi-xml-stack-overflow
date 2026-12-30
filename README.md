# Stack overflow in the generated OpenAPI XML comment cache

`Microsoft.AspNetCore.OpenApi` generates one method, `XmlCommentCache.GenerateCacheEntries()`, that adds every XML comment to a dictionary. With enough documented members, the stack frame of that method exceeds the thread's stack and the process crashes.

## Reproduce

Requires .NET SDK 10.0.405 and PowerShell 7.

On Windows:

```powershell
pwsh -NoProfile -File ./repro.ps1
```

On Linux, limit the stack to 1536 KB, the size `dotnet.exe` reserves on Windows. Use a new container or shut down running build servers first, because they keep the limit they started with.

```bash
dotnet build-server shutdown
(ulimit -S -s 1536 && pwsh -NoProfile -File ./repro.ps1)
```

The script writes `Example.cs`, an interface with 12,000 documented methods that the app never uses, and builds the project. Compilation succeeds. The build then runs `dotnet-getdocument` to write `obj/Repro.json`, and that process crashes in `GenerateCacheEntries()`.

| Platform | Reported error | `dotnet-getdocument` exit code |
| --- | --- | --- |
| Windows | `Stack overflow.` | -1073741571 |
| Linux | `Stack overflow.` or `System.AccessViolationException` | 134 |

## Controls

Both commands build successfully and write `obj/Repro.json`.

```powershell
# The same 12,000 methods and summaries, without <param> comments
pwsh -NoProfile -File ./repro.ps1 -NoParameterComments

# Fewer methods
pwsh -NoProfile -File ./repro.ps1 -Count 1000
```

A Release build uses a smaller frame, so it needs more methods to crash on Windows: `./repro.ps1 -Configuration Release -Count 24000`.

## .NET 11

In `global.json`, set the SDK to 11.0.101. In `Repro.csproj`, set the target framework to `net11.0` and both packages to 11.0.1.

## Measure the stack frame

Set these variables before running the script. The method prologue in `jit.log` shows the frame size.

```powershell
$env:DOTNET_JitDisasm = '*GenerateCacheEntries'
$env:DOTNET_JitStdOutFile = "$PWD/jit.log"
```
