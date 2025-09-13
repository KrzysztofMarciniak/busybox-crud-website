FROM alpine:latest

# Install Lighttpd and iptables
RUN apk add --no-cache lighttpd iptables sqlite

# Create directories
RUN mkdir -p /var/www/localhost/htdocs/cgi-bin \
    /var/www/localhost/htdocs/css \
    /var/lib/lighttpd 

# Copy files
COPY lighttpd.conf /etc/lighttpd/lighttpd.conf
COPY files/cgi-bin /var/www/localhost/htdocs/cgi-bin/
COPY files/css /var/www/localhost/htdocs/css/
COPY clean_csrf_db.sh /usr/local/bin/clean_csrf_db.sh
RUN chmod 700 /usr/local/bin/clean_csrf_db.sh
RUN chown root:root /usr/local/bin/clean_csrf_db.sh

# Permissions hardening
RUN chown root:root /etc/lighttpd/lighttpd.conf && chmod 0640 /etc/lighttpd/lighttpd.conf

RUN chown -R root:lighttpd /var/www/localhost/htdocs && \
    find /var/www/localhost/htdocs -type d -exec chmod 0750 {} \; && \
    find /var/www/localhost/htdocs -type f -exec chmod 0640 {} \;

RUN chown root:lighttpd /var/www/localhost/htdocs/cgi-bin/*.sh && \
    chmod 0750 /var/www/localhost/htdocs/cgi-bin/*.sh

RUN chown -R lighttpd:lighttpd /var/lib/lighttpd && \
    chmod 0750 /var/lib/lighttpd 

RUN chmod +x /var/www/localhost/htdocs/cgi-bin/*.sh

EXPOSE 80

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
