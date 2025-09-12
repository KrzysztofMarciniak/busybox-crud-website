#!/bin/sh
PASS_FILE="files/cgi-bin/password.sh"

echo "Enter new password: "
stty -echo
read password
stty echo
echo

# Hash the password
hashed=$(echo -n "$password" | sha256sum | awk '{print $1}')

# Save hashed password
echo "HASHED_PASS=$hashed" > "$PASS_FILE"

echo "Password saved to $PASS_FILE"
