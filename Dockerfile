FROM alpine:latest

# Install Lighttpd and iptables
RUN apk add --no-cache lighttpd iptables

# Create directories
RUN mkdir -p /var/www/localhost/htdocs/cgi-bin \
    /var/www/localhost/htdocs/css \
    /var/lib/lighttpd 

# Copy files
COPY lighttpd.conf /etc/lighttpd/lighttpd.conf
COPY files/cgi-bin /var/www/localhost/htdocs/cgi-bin/
COPY files/css /var/www/localhost/htdocs/css/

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

# Run iptables setup and lighttpd in one CMD
CMD iptables -F && \
    iptables -A INPUT -p tcp --syn --dport 80 -m connlimit --connlimit-above 10 --connlimit-mask 32 -j REJECT && \
    iptables -A INPUT -p tcp ! --syn -m state --state NEW -j DROP && \
    iptables -A INPUT -p tcp --tcp-flags ALL ALL -j DROP && \
    iptables -A INPUT -p tcp --tcp-flags ALL NONE -j DROP && \
    iptables -A INPUT -p icmp --icmp-type echo-request -m limit --limit 1/sec -j ACCEPT && \
    iptables -A INPUT -p icmp --icmp-type echo-request -j DROP && \
    iptables -A INPUT -p tcp --dport 80 -m state --state NEW -m hashlimit --hashlimit-name http --hashlimit-above 30/min --hashlimit-mode srcip --hashlimit-burst 10 -j DROP && \
    lighttpd -D -f /etc/lighttpd/lighttpd.conf

