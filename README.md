# Krzysztof’s Personal Website

#### “For those who value efficiency.”
The website was created with the **UNIX philosophy** in mind. Built on BusyBox’s ash shell and bundled utilities—`grep`, `awk`, `echo`, and `cat`—the backend composes small, focused tools into a powerful, efficient, and modular system.


## Features
- **Accessible, high-contrast, lightning-fast, fully functional without JavaScript, and licensed under the AGPL.**
- **BusyBox / ash** – with CGI allows for simple, fast, and powerful development stack.
- **Lighttpd** – a fast, efficient web server that minimizes overhead and maximizes performance.
- **iptables** – firewall protection and rate limiting to secure the server against abuse.

## Setup

```bash
# Clone the repository
git clone https://github.com/KrzysztofMarciniak/website
cd website

# Make the startup script executable
chmod +x ./start_server.sh

# Start the server
./start_server.sh
# Then open your browser at http://localhost:80

