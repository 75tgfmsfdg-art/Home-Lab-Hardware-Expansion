# Portable encrypted storage: safe setup and recovery

Use full-disk encryption for portable working storage and test the recovery path before storing important project data. On Windows, BitLocker To Go is available only on supported editions and file systems; check current Microsoft requirements. Other platforms have different disk-encryption tools and interoperability limits.

1. Identify the physical disk by model and serial in Disk Management before formatting. Confirm it contains no needed data; formatting destroys existing content.
2. Create a partition and file system appropriate to the operating systems that must read it.
3. Enable encryption and wait for the encryption percentage to reach 100% with protection on.
4. Save the recovery material offline in a separate, protected place. Never commit recovery passwords, external key files, private credentials, or vault contents to GitHub.
5. Disconnect and reconnect the disk, unlock it using the intended recovery mechanism, and verify a harmless sample file by SHA-256.
6. Keep a second encrypted backup for irreplaceable data. Encryption does not replace backup.

Use a password manager for secrets. Do not store disk recovery keys beside the disk they unlock.
