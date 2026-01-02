# Scripts

## watch-alerts.sh

File watcher that auto-processes job alerts through the full agent pipeline.

### What It Does

1. **Watches** `sources/` folder (and subfolders) for new `.txt` files
2. **Ignores** already-formatted files (anything starting with `YYYY-MM-DD__`)
3. **Triggers** Claude Code to run the full pipeline:
   - `job-alert-formatter` → formats raw alert into dated postcard file, deletes raw
   - `job-feed-digest` → creates summary with priority shortlist
   - `job-fit-filter` → evaluates jobs, logs decisions to `*__jobfit.txt` files

### Requirements

```bash
sudo apt install inotify-tools
```

### Usage

```bash
# Start the watcher (runs until Ctrl+C)
./scripts/watch-alerts.sh
```

Then paste/save raw job alert text into any `sources/<board>/` folder:
- `sources/indeed/my-alert.txt`
- `sources/lensa/new-jobs.txt`
- etc.

The watcher detects the new file and auto-processes it.

### How It Works

Uses `inotifywait` (Linux/WSL file monitoring tool) to watch for:
- `create` - new files created
- `moved_to` - files moved/pasted into the folder

When triggered, it calls `claude --print` with a prompt that runs all three agents in sequence.

### Cost

Each alert processed consumes Claude API tokens. No free tier exists for automation.

### Folder Structure

```
sources/
├── indeed/      ← paste Indeed alerts here
├── lensa/       ← paste Lensa alerts here
├── linkedin/    ← paste LinkedIn alerts here
├── monster/     ← paste Monster alerts here
├── ziprecruiter/
├── google-jobs/
├── glassdoor/
├── dice/
└── recruiter/   ← paste recruiter emails here
```
