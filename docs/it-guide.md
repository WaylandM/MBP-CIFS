# IT guide: installing and maintaining the copy tools

This guide is for IT and facility staff who install, configure and support the copy
tools. For instructions aimed at instrument users, see the [user guide](user-guide.md).

## Contents

- [Overview](#overview)
- [Requirements](#requirements)
- [Installing on a PC](#installing-on-a-pc)
- [Launching the tools](#launching-the-tools)
- [Configuration](#configuration)
- [How the tools work](#how-the-tools-work)
- [Security notes](#security-notes)
- [Troubleshooting](#troubleshooting)
- [Making changes](#making-changes)

## Overview

The three copy tools are variations on one Windows Forms PowerShell script. They copy
data to a CIFS/SMB share with robocopy, signing in with the user's credentials,
without mapping a network drive.

| Script | Destination | Sign-in | Instrument mode |
| --- | --- | --- | --- |
| [`RFS_robocopy_instrument.ps1`](../scripts/RFS_robocopy_instrument.ps1) | Top level of RFS (`\\blue.cam.ac.uk\rfs\`) | `BLUE\<CRSid>` | **On** |
| [`RFS_file_transfer.ps1`](../scripts/RFS_file_transfer.ps1) | Top level of RFS (`\\blue.cam.ac.uk\rfs\`) | `BLUE\<CRSid>` | Off |
| [`Santos-NAS-Dory.ps1`](../scripts/Santos-NAS-Dory.ps1) | `\\Santos-NAS-dory.zoo.private.cam.ac.uk\share` | Local NAS account | Off |
| [`file_permissions.ps1`](../scripts/file_permissions.ps1) | Not a copy tool: locks down the folder that holds the scripts | Run as administrator | — |

**Instrument mode** is for shared instrument PCs. Once a copy starts, every control
is locked. When it finishes, the share is always disconnected and the stored
credentials cleared, whatever the **Disconnect share after copy** box says, and the
window closes after 3 seconds.

On the RFS tools, users must type their folder on RFS (for example
`rfs-MBP-pilot-JZJMM0uysD4\users\<CRSid>`). The tool won't start a copy without one.
On the NAS tool the folder is optional, and a blank folder means the share root.

## Requirements

- **Windows 10 or 11** with **Windows PowerShell 5.1** (built in) or PowerShell 7.
  The scripts use Windows Forms, so they only run on Windows.
- **robocopy**, `cmdkey` and `net use` (all built in to Windows).
- **Network access to the share:** a connection to the University network (CUDN) or
  the University VPN for RFS. The NAS must be reachable from the PC.

## Installing on a PC

1. Copy the scripts to a folder on the PC, for example `E:\file_transfer_tools`.
   Only copy the tools that PC needs.
2. Lock the folder down so users can run the scripts but not change them. Edit
   `$path` at the top of [`file_permissions.ps1`](../scripts/file_permissions.ps1)
   if your folder is different, then run it in an **administrator** PowerShell window:

   ```powershell
   .\file_permissions.ps1
   ```

   It removes inherited permissions from the folder, then grants:

   | Account | Access |
   | --- | --- |
   | Administrators | Full control |
   | SYSTEM | Full control |
   | Users | Read and run |

   These apply to the folder, its sub-folders and files. Check the result with
   `icacls E:\file_transfer_tools`.

3. If the scripts were downloaded from the internet (for example as a ZIP from
   GitHub), Windows may block them. Unblock them once:

   ```powershell
   Get-ChildItem E:\file_transfer_tools\*.ps1 | Unblock-File
   ```

4. Test a copy with your own account before handing the PC back to users.

## Launching the tools

Users currently start a tool by right-clicking it and choosing **Run with
PowerShell**. This runs the script in Windows PowerShell 5.1. Unless the machine's
execution policy is `AllSigned`, this menu item bypasses the execution policy for
that one run, so no policy change is needed.

**Optional: a desktop shortcut.** To give users something to double-click instead,
create a shortcut with this target (change the path and script to suit):

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "E:\file_transfer_tools\RFS_robocopy_instrument.ps1"
```

`-WindowStyle Hidden` hides the PowerShell console behind the tool's window.

## Configuration

All settings are near the top of each script, under **SITE CONFIGURATION**.

| Setting | Scripts | Meaning |
| --- | --- | --- |
| `$SHARE_ROOT` | All | UNC path of the share. The user's folder is added to the end of this. |
| `$SHARE_SERVER` | All | Server name only, used when storing credentials with `cmdkey`. Must match the server in `$SHARE_ROOT`. |
| `$DOMAIN` | RFS tools | Domain added in front of the username (`BLUE`). |
| `$script:instrumentMode` | `RFS_robocopy_instrument.ps1` | `$true` for instrument mode, at the very top of the script. Set to `$false` to turn it off. |

To make a tool for another NAS, copy `Santos-NAS-Dory.ps1`, then change
`$SHARE_ROOT`, `$SHARE_SERVER` and the window titles (`$form.Text` and
`$lblTitle.Text`).

## How the tools work

### Signing in

When the user clicks **Test Connection** or **Start Copy**, the tool:

1. Stores the username and password for `$SHARE_SERVER` in Windows Credential
   Manager with `cmdkey`, so that robocopy (a separate process) can use them.
2. Checks the credentials with `net use \\<server> /persistent:no`, then drops that
   connection straight away. If the check fails, the stored credential is deleted
   and an error is shown.

To sign out, the tool runs `net use \\<server> /delete` and
`cmdkey /delete:<server>`. It does this:

- at the end of a copy, if **Disconnect share after copy** is ticked (always, in
  instrument mode)
- whenever the window closes, however it is closed: with the **X**, after only a
  **Test Connection**, or after a copy with **Disconnect share after copy** unticked.

### Copying

Every copy runs robocopy with these options:

| Option | Meaning |
| --- | --- |
| `/COPY:DT` | Copy file data and timestamps only (not attributes, owner or permissions) |
| `/NODCOPY` | Don't copy folder timestamps or attributes |
| `/R:3 /W:5` | Retry a failed file 3 times, 5 seconds apart |
| `/NP /NDL /BYTES` | Output settings the tool relies on to read robocopy's progress |

**Directory mode** also uses `/E` (include sub-folders, even empty ones) and `/Z`
(restartable mode). The selected folder is copied *into* the destination, so
`D:\Data\Run1` ends up as `<destination>\Run1`.

**File selection mode** runs robocopy once per file. All selected files go straight
into the destination folder, without their original folders. If two selected files
have the same name, the second one replaces the first on the share (when
**Overwrite existing files** is ticked).

### The "Overwrite existing files" option

| Setting | robocopy options | Result |
| --- | --- | --- |
| Ticked *(default)* | *(none)* | New files are copied. A file already on the share is replaced if it differs in size or timestamp. Identical files are skipped. |
| Unticked | `/XC /XN /XO` | Only files missing from the share are copied. Existing files are never replaced, whether the source copy is newer, older or a different size. |

The summary at the end shows files copied, failed and skipped. The skipped and
failed figures come from robocopy's own end-of-job summary.

## Security notes

- **Credentials are stored in Credential Manager while the window is open.** This
  is needed so robocopy can authenticate. They are removed when the copy finishes
  (if **Disconnect share after copy** is ticked) and always when the window closes.
  The one exception is if the PowerShell process is killed (for example by closing
  the PowerShell console window, ending it in Task Manager, or a crash or power
  cut), as the script can't tidy up. To remove a leftover credential:

  ```bat
  cmdkey /delete:blue.cam.ac.uk
  ```

- **Signing out also removes any credential the user saved themselves** for the
  same server, for example from mapping a drive with "Remember my credentials".
- **The password is passed on the command line** to `cmdkey` and `net use`. While
  those commands run, an administrator or monitoring software that records process
  command lines could see it. Robocopy itself is not given the password.
- **Users can read the scripts** (needed to run them), so never put passwords or
  other secrets in them.

## Troubleshooting

| Problem | Likely cause and fix |
| --- | --- |
| **Connection failed** | Wrong username or password, or no route to the server. Check the PC is on CUDN or the VPN, and try `ping blue.cam.ac.uk`. For the NAS, check the user has a NAS account. |
| **Error 1219** (multiple connections to a server) | The PC already has a connection to that server under different credentials, for example a mapped drive. Run `net use` to list connections and remove the conflicting one with `net use <drive or path> /delete`. |
| **Access denied** during the copy | The user doesn't have write access to the folder they typed. Check the path and their RFS project membership. |
| **Finished with errors** | Look for `ERROR` lines in the log. Common causes are files locked by acquisition software, or paths longer than 260 characters on the source. |
| The tool doesn't open from **Run with PowerShell** | The execution policy may be `AllSigned`, or the files may be blocked. See [Installing on a PC](#installing-on-a-pc), or use the [shortcut](#launching-the-tools). Running the script from a PowerShell window shows the actual error. |
| Log shows odd characters instead of ✔ or — | The script was saved without a UTF-8 BOM. Re-save it as **UTF-8 with BOM** (Windows PowerShell 5.1 needs this). |

## Making changes

- The three copy tools share most of their code. If you fix a bug in one, make the
  same change in the other two.
- Save scripts as **UTF-8 with BOM**. Windows PowerShell 5.1 misreads UTF-8 files
  without a BOM, which can garble the interface text and even break the script.
- Test changes in Windows PowerShell 5.1 (the version **Run with PowerShell**
  uses), not only in PowerShell 7.
- Test both **Directory** and **File selection** modes, with **Overwrite existing
  files** both ticked and unticked, against a test folder on the share.
