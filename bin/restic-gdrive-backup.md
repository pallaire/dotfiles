# Restic backup: how to test and restore

The `restic-gdrive-backup.sh` script backs up these folders to the restic repository at `/mnt/BackupDrive/restic`:

- Google Drive (Insync)
- `~/Pictures`
- `~/Documents`
- `~/.config`
- `~/devs`

Cron schedule:

```
30 2 * * *   ~/bin/restic-gdrive-backup.sh nightly   # every night at 02:30
0 1 1 */2 *  ~/bin/restic-gdrive-backup.sh full      # 01:00 on the 1st, every 2 months
```

Snapshots older than 6 months are deleted automatically.

## 1. Set up your shell

restic needs to know where the repository is and where the password file is. Run this first, or add it to `~/.bashrc`:

```bash
export RESTIC_REPOSITORY=/mnt/BackupDrive/restic
export RESTIC_PASSWORD_FILE=~/.config/restic/gdrive.pass
```

## 2. See what's in the backup

```bash
restic snapshots                         # list all snapshots (ID, date, size)
restic ls latest | less                  # every file in the latest snapshot
restic ls latest | grep -i "taxes"       # look for a file
restic find "*.pdf" --path ~/Documents   # find files across all snapshots
restic diff <old-id> <new-id>            # what changed between two snapshots
```

## 3. Get files back

### Option A: browse it like a folder

This is the easiest way to check the backup.

```bash
mkdir -p ~/restic-mnt
restic mount ~/restic-mnt     # stays running; open another terminal or a file manager
# browse ~/restic-mnt/snapshots/latest/home/pallaire/...
# copy out whatever you need, then Ctrl+C to unmount
```

### Option B: restore to a scratch folder

Don't restore on top of your live files.

```bash
# one folder from the latest snapshot
restic restore latest --target ~/restore-test --include "/home/pallaire/Documents"

# a single file from a specific snapshot
restic restore <snapshot-id> --target ~/restore-test --include "/home/pallaire/Documents/some/file.pdf"
```

The files come back under their full original path, for example `~/restore-test/home/pallaire/Documents/...`.

## 4. A real restore test

Do this every few months. It's the only way to know the backup actually works.

```bash
restic restore latest --target ~/restore-test --include "/home/pallaire/Pictures"
diff -rq ~/Pictures ~/restore-test/home/pallaire/Pictures && echo "IDENTICAL"
rm -rf ~/restore-test
```

`diff` might list a few files you changed since the last backup. Anything else means a problem.

## 5. Check that the repository is healthy

```bash
restic check                          # quick structure check
restic check --read-data-subset=5%    # also reads back 5% of the actual data
```

The `full` run already does a 10% data check every two months.

## Other useful commands

- **See the log:** `tail -50 ~/.local/state/restic/gdrive-backup.log`
- **Run a backup now:** `~/bin/restic-gdrive-backup.sh nightly`
- **Skip a folder without editing the script:** create an empty `.nobackup` file in it.

## Keep a copy of the password

Keep a copy of `~/.config/restic/gdrive.pass` somewhere other than this machine and the backup drive, like a password manager. Without it, the backups can't be decrypted. If this PC dies, the backup drive alone won't get you anything back.
