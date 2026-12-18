# MBP-CIFS

Tools for copying data from Microscopy Bioscience Platform (MBP) instrument PCs to the
University Information Services' **Research File Share (RFS)** and other CIFS/SMB
storage, without mapping a network drive.

Each tool is a PowerShell script with a simple window. Users enter their username
and password, choose a folder or files, and the tool copies them to the share with
robocopy. When it has finished, it signs out of the share again.

## Documentation

| Guide | For |
| --- | --- |
| [User guide](docs/user-guide.md) | Instrument users: how to copy your data to RFS or the lab NAS |
| [IT guide](docs/it-guide.md) | IT and facility staff: installing, configuring and supporting the tools |

## Scripts

| Script | Purpose |
| --- | --- |
| [`RFS_robocopy_instrument.ps1`](scripts/RFS_robocopy_instrument.ps1) | Copy to RFS from a **shared instrument PC**. The window locks during the copy, then signs out and closes itself. |
| [`RFS_file_transfer.ps1`](scripts/RFS_file_transfer.ps1) | Copy to RFS from other PCs. The window stays open for further copies. |
| [`Santos-NAS-Dory.ps1`](scripts/Santos-NAS-Dory.ps1) | Copy to the Santos lab NAS (Dory) using a NAS account. |
| [`file_permissions.ps1`](scripts/file_permissions.ps1) | Admin script that locks down the folder holding the tools, so users can run them but not edit them. |

## Quick start

1. Copy the scripts to the instrument PC and run `file_permissions.ps1` as an
   administrator. See the [IT guide](docs/it-guide.md#installing-on-a-pc).
2. Users right-click a tool and choose **Run with PowerShell**. See the
   [user guide](docs/user-guide.md#copy-your-files).

## Requirements

- Windows 10 or 11 with Windows PowerShell 5.1 or later
- A connection to the University network or VPN (for RFS)

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── it-guide.md
│   └── user-guide.md
└── scripts/
    ├── file_permissions.ps1
    ├── RFS_file_transfer.ps1
    ├── RFS_robocopy_instrument.ps1
    └── Santos-NAS-Dory.ps1
```
