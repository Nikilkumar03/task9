Sure — here’s the same **README.md** version without emojis or decorative symbols:

---

# create_users.sh — Automated User and Group Management Script

## Overview

`create_users.sh` is a secure and automated Bash script for bulk user creation and group management on Linux systems.
It reads from a formatted input file (e.g., `users.txt`), creates users, assigns groups, sets permissions, and logs all actions.

---

## Features

* Creates users, personal groups, and additional groups automatically
* Generates strong random passwords (using `python3` or `openssl`)
* Forces users to change passwords on their first login
* Creates a secure password file (`/var/secure/user_passwords.csv`)
* Logs all operations in `/var/log/user_management.log`
* Skips invalid or duplicate entries gracefully

---

## Directory Structure

```
project/
├── create_users.sh
├── users.txt
└── README.md
```

---

## Input File Format (`users.txt`)

Each line should follow this format:

```
username;group1,group2,group3
```

### Example:

```
# username ; groups (comma-separated)
john;developers,admins
emma;hr
rohit;finance,managers
# comment lines are ignored
```

Notes:

* Lines starting with `#` are treated as comments
* Blank lines are ignored
* The `;` separator is mandatory

---

## Prerequisites

* Linux system (Debian, Ubuntu, CentOS, etc.)
* Root privileges (run with `sudo`)
* `python3` (preferred) or `openssl` installed

---

## Usage

### 1. Make the script executable:

```bash
chmod +x create_users.sh
```

### 2. Run the script with your input file:

```bash
sudo ./create_users.sh users.txt
```

---

## Output Files and Logs

| File                             | Purpose                                  | Permissions       |
| -------------------------------- | ---------------------------------------- | ----------------- |
| `/var/log/user_management.log`   | Logs all script actions                  | `rw-r--r-- (644)` |
| `/var/secure/user_passwords.csv` | Stores generated usernames and passwords | `rw------- (600)` |

---

## Sample Log Output

```
2025-10-06 10:23:55 - INFO - Created personal group john
2025-10-06 10:23:56 - INFO - Created user john
2025-10-06 10:23:56 - INFO - User creation completed!
```

---

## Security Notes

* The password file (`/var/secure/user_passwords.csv`) is readable only by root.
* Users are required to change their password on first login.
* Run the script only with `sudo` or as root.

---

## Troubleshooting

| Issue                       | Possible Cause                    | Fix                        |
| --------------------------- | --------------------------------- | -------------------------- |
| `Run as root (use sudo)`    | Not running with admin privileges | Run using `sudo`           |
| `Input file does not exist` | Incorrect file path               | Check the `users.txt` path |
| `Invalid format` warning    | Missing `;` or commas in the line | Fix the file format        |

---

## License

This script is released under the MIT License.
You are free to modify and reuse it for internal automation purposes.

---

Would you like me to format this as a ready-to-save `README.md` file so you can commit it to your GitHub repo?
