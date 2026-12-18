# User guide: copying your data off the instrument PC

This guide explains how to copy your files from a microscope or instrument PC to
the University's **Research File Share (RFS)**, or to the lab NAS, using the copy tools
on the PC.

You don't need to map a network drive. The tool signs in to the share for you,
copies your files, then signs out again.

## Contents

- [Which tool should I use?](#which-tool-should-i-use)
- [Before you start](#before-you-start)
- [Copy your files](#copy-your-files)
- [Options](#options)
- [When the copy finishes](#when-the-copy-finishes)
- [Troubleshooting](#troubleshooting)

## Which tool should I use?

| Tool | Copies to | Use it on |
| --- | --- | --- |
| `RFS_robocopy_instrument.ps1` | Research File Share | Shared instrument PCs |
| `RFS_file_transfer.ps1` | Research File Share | Other PCs, where you may want to do several copies in a row |
| `Santos-NAS-Dory.ps1` | Santos lab NAS (Dory) | PCs that send data to the lab NAS |

If you are not sure which to use, ask the facility staff.

## Before you start

You will need:

- **Your CRSid and UIS password** for RFS, or your **NAS account** for the lab NAS.
- **Your folder on RFS**, for example
  `rfs-MBP-pilot-JZJMM0uysD4\users\<CRSid>`. Facility staff can tell you yours.

The PC must be on the University network. If it isn't, it must be connected to the
University VPN.

## Copy your files

### 1. Open the tool

Find the tool in the folder your facility uses (for example
`E:\file_transfer_tools`). Right-click it and choose **Run with PowerShell**.
On Windows 11, if you can't see it, click **Show more options** first.

A blue PowerShell window may open briefly, followed by the copy tool. Leave the
PowerShell window open while you work.

### 2. Sign in

Under **Credentials**:

- **Username:** type your CRSid, for example `ab123`. The `BLUE\` part is added
  for you. (On the NAS tool, type your NAS username instead.)
- **Password:** type your password. Tick **Show** if you want to check it.

### 3. Choose what to copy

Under **Source**, pick one of:

- **Directory:** copies a whole folder, including everything inside it. Click
  **Browse…** to choose it. The folder itself is created on the share, so copying
  `D:\Data\2026-12-18` gives you a `2026-12-18` folder in your destination.
- **File selection:** copies individual files. Click **Add Files…** to choose them
  (you can add files from several folders). Select a file and click **Remove** to
  take it off the list. All the files go straight into your destination folder,
  without their original folders.

### 4. Choose where to copy to

Under **Destination**:

1. Click **Test Connection** to check your username and password. A message tells
   you whether it worked.
2. In **Folder on RFS**, type your folder, for example
   `rfs-MBP-pilot-JZJMM0uysD4\users\ab123`.
   You can add a sub-folder on the end, such as
   `rfs-MBP-pilot-JZJMM0uysD4\users\ab123\2026-12-18`. It's created if it
   doesn't exist yet.
   You can also click **Browse…** (available after a successful test) to pick a folder.

On the NAS tool, the folder is optional: leave it blank to copy to the top of the
share.

### 5. Start the copy

Click **▶ Start Copy**. The progress bar and the log at the bottom of the window
show each file as it is copied.

## Options

| Option | Ticked | Unticked |
| --- | --- | --- |
| **Overwrite existing files** *(ticked by default)* | If a file with the same name is already on the share and is different, it is replaced with your copy. Identical files are skipped. | Files already on the share are never replaced. Only files that aren't there yet are copied. |
| **Disconnect share after copy** *(ticked by default)* | You are signed out of the share when the copy finishes. | You stay signed in, so you can do another copy straight away. You are signed out when you close the window. |

On instrument PCs (**Instrument Mode** in the window title), you are always signed
out at the end, whatever **Disconnect share after copy** is set to.

## When the copy finishes

The log and the status line show a summary, for example:

```text
✔  Complete — 120 file(s) copied, 3 skipped (already on the share).
```

**On instrument PCs,** the window closes by itself 3 seconds after the copy
finishes, and you are signed out of the share. All the buttons are locked while the
copy runs, so leave it to finish.

**On other PCs,** the window stays open so you can do another copy. Close the
window when you've finished: this always signs you out of the share.

> **Close the copy tool's window, not the PowerShell window behind it.** Closing
> the PowerShell window stops the tool before it can sign you out.

> **Check your data before deleting anything from the instrument PC.** Open your
> folder on RFS or the NAS and make sure everything is there.

## Troubleshooting

| Problem | What to try |
| --- | --- |
| **Connection failed** when you click **Test Connection** | Check your CRSid and password. Make sure the PC is on the University network or VPN. Type only your CRSid, not `BLUE\` in front of it. |
| **"Please enter your folder on RFS"** | Type your folder in **Folder on RFS** before starting. |
| **Access denied** in the log | You may not have access to that folder. Check the folder path with facility staff. |
| **Finished with errors** | Some files didn't copy. They might be open in another program (such as the acquisition software). Close it and run the copy again with **Overwrite existing files** ticked. Files that copied the first time are skipped. |
| The tool doesn't open when you choose **Run with PowerShell** | Ask facility staff, who can check the PC's settings. |

For anything else, contact the facility staff and include a screenshot of the log.
