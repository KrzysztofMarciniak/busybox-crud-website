FROM alpine:latest

RUN apk add --no-cache lighttpd

# Create directories
RUN mkdir -p /var/www/localhost/htdocs/cgi-bin \
    /var/www/localhost/htdocs/css \
    /var/lib/lighttpd \
    /tmp/cache

# Copy files
COPY lighttpd.conf /etc/lighttpd/lighttpd.conf
COPY files/cgi-bin /var/www/localhost/htdocs/cgi-bin/
COPY files/css /var/www/localhost/htdocs/css/

# Permissions hardening

# Config file: root-owned, readable by Lighttpd
RUN chown root:root /etc/lighttpd/lighttpd.conf && chmod 0640 /etc/lighttpd/lighttpd.conf

# Document root: root-owned, group lighttpd, dirs 750, files 640
RUN chown -R root:lighttpd /var/www/localhost/htdocs && \
    find /var/www/localhost/htdocs -type d -exec chmod 0750 {} \; && \
    find /var/www/localhost/htdocs -type f -exec chmod 0640 {} \;

# CGI scripts: root-owned, group lighttpd, executable
RUN chown root:lighttpd /var/www/localhost/htdocs/cgi-bin/*.sh && \
    chmod 0750 /var/www/localhost/htdocs/cgi-bin/*.sh

# Runtime directories: lighttpd-owned, writable
RUN chown -R lighttpd:lighttpd /var/lib/lighttpd /tmp/cache && \
    chmod 0750 /var/lib/lighttpd /tmp/cache

# Make CGI scripts executable just in case
RUN chmod +x /var/www/localhost/htdocs/cgi-bin/*.sh

# Expose HTTP port
EXPOSE 80

# Start Lighttpd
CMD ["lighttpd", "-D", "-f", "/etc/lighttpd/lighttpd.conf"]

