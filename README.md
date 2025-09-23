# busybox crud website

A minimalist web app built entirely with BusyBox and shell scripts.
This project is an exercise in applying the **UNIX philosophy** to web development.

<img width="727" height="636" alt="Screenshot 2025-09-24 at 00-02-44 Simple Website" src="https://github.com/user-attachments/assets/c10685c6-570f-48c8-9b58-316dad3c42d8" />
<img width="685" height="635" alt="Screenshot 2025-09-24 at 00-03-08 Simple Website" src="https://github.com/user-attachments/assets/3bb9ac59-fdd2-4038-bc76-b4d93a6ed38a" />
<img width="276" height="650" alt="Screenshot 2025-09-24 at 00-03-36 Simple Website" src="https://github.com/user-attachments/assets/6b029980-09e1-4942-bd63-b63b1d6efafe" />
<img width="428" height="655" alt="Screenshot 2025-09-24 at 00-04-03 Simple Website" src="https://github.com/user-attachments/assets/1f378b1a-24b8-4f98-b5ce-730ea2759323" />
<img width="480" height="636" alt="Screenshot 2025-09-24 at 00-04-25 Simple Website" src="https://github.com/user-attachments/assets/af20d9f2-f88f-4b43-9f02-edd6a3065d8a" />

## Features
- Accessible, high-contrast, light and dark theme, fast, works without JavaScript, AGPL-licensed.
- Alpine Linux – minimal, secure base.
- BusyBox / ash – CGI with grep, awk, cat, echo. Simple and powerful.
- Lighttpd – small and fast. 
- iptables – firewall + rate limiting. 
- gzip – compresses output to save bandwidth.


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
```
#### Then open your browser at:
👉 [http://localhost:80/login](http://localhost:80/login)

