# SMsh.sh

[![CI](https://github.com/kleinpanic/SMsh/actions/workflows/ci.yml/badge.svg)](https://github.com/kleinpanic/SMsh/actions/workflows/ci.yml)

SMsh.sh is a Bash script for sending SMS messages via email-to-SMS gateways using **msmtp**. It sends to a single 10-digit phone number or to every number listed in a text file.

## Features

- **SMS via email gateways:** without `-c`, each number is tried at every built-in gateway (AT&T, Sprint, T-Mobile, Verizon, Republic Wireless, Cricket, Virgin Mobile, Plus GSM).
- **Concurrent sending:** up to 5 sends in parallel, with a 2-second pause after each.
- **Interactive mode:** prompts for the target, message, subject, repeat count and carrier.
- **Dry run:** prints the gateway addresses it would use and sends nothing (msmtp not required).
- **Disposable sender:** `-T N` sends from a Guerrilla Mail address that is replaced every N minutes.
- **Daemon mode:** `-d` runs it in the background, logging to `./smsh.log` with its PID in `./smsh.pid`.
- **Signal handling:** SIGINT/SIGTERM kill its child processes and exit cleanly.

## Requirements

- Bash
- [msmtp](https://marlam.de/msmtp/), configured in `~/.msmtprc` with an account that can send mail
- `curl` and GNU `grep` (with `-P`), only for `-T/--temp-email`

On Debian/Ubuntu: `sudo apt install msmtp curl`

## Install

```bash
git clone https://github.com/kleinpanic/SMsh.git
cd SMsh
./SMsh.sh --help
```

To read the man page: `man ./SMsh.1`

## Usage

```bash
./SMsh.sh [options] <phone_number|path_to_file.txt>
```

| Option | Description |
| --- | --- |
| `-m, --message "text"` | Message body (default: `Hello, this is a test message from bash!`) |
| `-s, --subject "text"` | Subject (default: `SMS`) |
| `-r, --repeat N` | Send N times (default: 1) |
| `-c, --carrier "@domain"` | Use only this gateway, e.g. `@vtext.com` |
| `-i, --interactive` | Prompt for inputs |
| `--dry-run` | Preview the addresses without sending |
| `-x, --debug` | Show msmtp's verbose SMTP output |
| `-d, --daemon` | Run as a background daemon |
| `-T, --temp-email N` | Send from a disposable address, rotated every N minutes |
| `-V, --version` | Print the version and exit |
| `-h, --help` | Show help and exit |

A numbers file has one 10-digit number per line; blank lines are skipped.

With `-T`, your `~/.msmtprc` is copied to a private (mode 0600) temp file with the `from` address overridden, and the file is deleted when the script exits.

### Examples

Preview where a message to one number would go:

```bash
./SMsh.sh 1234567890 --dry-run
```

Send a custom message to every number in a file, three times, through Verizon only:

```bash
./SMsh.sh numbers.txt -m "Your custom message" -s "Alert" -r 3 -c @vtext.com
```

## Testing

`tests/offline.sh` checks the help, version, argument validation and dry-run output with stubbed `msmtp` and `curl`, so nothing is ever sent. CI runs it with ShellCheck and `bash -n` on every push and pull request.

```bash
bash tests/offline.sh
```

## Future Improvements

See [TODO.md](TODO.md) for planned enhancements.

## License

This project is licensed under the MIT License. See [LICENSE](LICENSE).
