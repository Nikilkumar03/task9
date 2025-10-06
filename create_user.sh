#!/usr/bin/env bash
# create_users.sh - Automated user and group management script
# Usage: sudo ./create_users.sh users.txt
 
LOG_FILE="/var/log/user_management.log"
PASS_DIR="/var/secure"
PASS_FILE="$PASS_DIR/user_passwords.csv"
 
# Logging functions
log_info() { echo "$(date '+%F %T') - INFO - $*" | tee -a "$LOG_FILE"; }
log_warn() { echo "$(date '+%F %T') - WARN - $*" | tee -a "$LOG_FILE"; }
log_error() { echo "$(date '+%F %T') - ERROR - $*" | tee -a "$LOG_FILE" >&2; }
 
# Must be root
if [ "$EUID" -ne 0 ]; then
  echo "Run as root (use sudo)"
  exit 1
fi
 
# Input validation
if [ -z "$1" ]; then
  echo "Usage: $0 users_file"
  exit 2
fi
 
INPUT_FILE="$1"
if [ ! -f "$INPUT_FILE" ]; then
  log_error "Input file $INPUT_FILE does not exist"
  exit 3
fi
 
# Setup directories
mkdir -p "$PASS_DIR"
chmod 700 "$PASS_DIR"
chown root:root "$PASS_DIR"
 
touch "$LOG_FILE"
chmod 644 "$LOG_FILE"
chown root:root "$LOG_FILE"
 
if [ ! -f "$PASS_FILE" ]; then
  echo "username,password" > "$PASS_FILE"
  chmod 600 "$PASS_FILE"
  chown root:root "$PASS_FILE"
fi
 
# Password generator
generate_password() {
  if command -v python3 >/dev/null 2>&1; then
    python3 - <<'PY'
import secrets, string
alphabet = string.ascii_letters + string.digits + '!@#$%&*()-_+='
print(''.join(secrets.choice(alphabet) for _ in range(16)))
PY
  else
    openssl rand -base64 12 | tr -d ',\n' | head -c 16
  fi
}
 
# Process input file
while IFS= read -r raw_line || [ -n "$raw_line" ]; do
  line="$(echo "$raw_line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  [ -z "$line" ] && continue
  [[ "$line" =~ ^# ]] && continue
 
  if [[ "$line" != *";"* ]]; then
    log_warn "Invalid format: $line"
    continue
  fi
 
  username="${line%%;*}"
  groups_str="${line#*;}"
  username="$(echo "$username" | tr -d '[:space:]')"
  groups_str="$(echo "$groups_str" | sed 's/[[:space:]]//g')"
 
  [ -z "$username" ] && continue
 
  # Personal group
  if ! getent group "$username" >/dev/null 2>&1; then
    groupadd "$username"
    log_info "Created personal group $username"
  fi
 
  # Extra groups
  extra_groups=""
  if [ -n "$groups_str" ]; then
    IFS=',' read -ra arr <<< "$groups_str"
    for g in "${arr[@]}"; do
      getent group "$g" >/dev/null 2>&1 || groupadd "$g"
    done
    extra_groups="$(IFS=','; echo "${arr[*]}")"
  fi
 
  if id "$username" >/dev/null 2>&1; then
    log_warn "User $username already exists"
    usermod -aG "$extra_groups" "$username" 2>/dev/null
  else
    if [ -n "$extra_groups" ]; then
      useradd -m -g "$username" -G "$extra_groups" -s /bin/bash "$username"
    else
      useradd -m -g "$username" -s /bin/bash "$username"
    fi
    password="$(generate_password)"
    echo "$username:$password" | chpasswd
    echo "$username,$password" >> "$PASS_FILE"
    chmod 600 "$PASS_FILE"
    chown root:root "$PASS_FILE"
    chage -d 0 "$username"
    chmod 700 "/home/$username"
    chown -R "$username":"$username" "/home/$username"
    log_info "Created user $username"
  fi
done < "$INPUT_FILE"
 
log_info "User creation completed!"
