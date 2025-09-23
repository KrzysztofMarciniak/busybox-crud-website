# Krzysztof’s Personal Website

#### “For those who value efficiency.”
This website was created as an exercise in applying the **UNIX philosophy** to web development.

Built with BusyBox’s ash shell and core utilities—`grep`, `awk`, `echo`, and `cat`—the backend combines small, focused tools into a powerful, efficient, and modular system.

## Features
- **Accessible, high-contrast, lightning-fast, fully functional without JavaScript, and licensed under the AGPL.**
- **BusyBox / ash** – with CGI allows for simple, fast, and powerful development stack.
- **Lighttpd** – a fast, efficient web server that minimizes overhead and maximizes performance.
- **iptables** – firewall protection and rate limiting to secure the server against abuse.

## Setup

```bash
# Clone the repository
git clone https://github.com/KrzysztofMarciniak/busybox-crud-website;
cd website;

# Create your admin password
chmod +x ./create_password.sh ; ./create_password.sh;
# modify static text
vi files/cgi-bin/partials/variables.sh;

# Start the server
chmod +x ./start_server.sh; ./start_server.sh

# Then open your browser at http://localhost:80/login


