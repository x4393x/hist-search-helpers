# hist-search-helpers

Substring search over your bash history with deduplication and timestamps.

```sh
./bin/hist-search -f ~/.bash_history git
2024-02-11T09:14:03  git rebase -i HEAD~3
2024-02-11T11:02:47  git switch -c fix/history-parser
```

## Quick start

```sh
git clone https://github.com/x4393x/hist-search-helpers.git
cd hist-search-helpers
./tests/run_tests.sh
./bin/hist-search -n 5 make
```

The scripts need bash and nothing else. Point `-f` at any file that uses the
usual `#<epoch>` timestamp markers, or leave it out to read `$HISTFILE`.

## How it works

1. `hist_parse_records` pairs each `#<epoch>` line with the command that follows
   it and falls back to a zero stamp when the file has no timestamps.
2. `hist_dedupe` keeps the most recent copy of every command.
3. `hist_filter_pattern` matches the pattern case-insensitively with `grep -F`.
4. The render step applies `max_results` and prints `timestamp<TAB>command`.

## Options

| Flag | Meaning |
| --- | --- |
| `-f, --file PATH` | history file to read, default `$HISTFILE` |
| `-c, --config PATH` | TOML config, default `config/history.toml` |
| `-n, --max COUNT` | result limit, overrides the config |
| `--no-dedupe` | keep repeated commands |
| `--no-timestamps` | print commands without the time column |
| `--archive` | copy the rendered output into the archive directory |

Exit codes: `0` for a normal run, `1` when the history file is unreadable and
`2` for bad arguments.

## Configuration

`config/history.toml` holds the defaults:

```toml
[search]
dedupe = true
max_results = 40
min_length = 3

[timestamps]
enabled = true
format = "%Y-%m-%dT%H:%M:%S"
```

`min_length` drops short noise like a bare `ls`. The archive block sets where
`--archive` writes and how many days of captures `bin/hist-archive` keeps.

## Archive output

```sh
./bin/hist-search --archive docker
archived 6 result(s) to /home/you/.local/share/hist-search/search-20240211T090203Z.log
```

Prune old captures with `./bin/hist-archive --keep-days 14`; add `--dry-run`
to see the files before anything is deleted.

## Development and tests

```sh
./tests/run_tests.sh
```

The suite runs `bash -n` over every script, parses the config with the Python
standard library, and checks dedupe, filtering and limits against a fixture
history file. Shellcheck is clean at the error level.

## Limits

Timestamps only appear when the history file was written with `HISTTIMEFORMAT`
set. Large files are read in full, so a few hundred thousand lines take a
moment. MIT licensed.
