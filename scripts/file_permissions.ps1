# path to scripts - change as applicable
$path = "E:\file_transfer_tools"

# Remove inherited permissions, then grant explicitly
icacls $path /inheritance:r
icacls $path /grant "Administrators:(OI)(CI)F" "SYSTEM:(OI)(CI)F" "Users:(OI)(CI)RX"
