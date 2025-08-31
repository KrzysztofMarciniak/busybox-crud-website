FROM alpine:latest

RUN apk add --no-cache lighttpd 

RUN mkdir -p /var/www/localhost/htdocs/cgi-bin

COPY lighttpd.conf /etc/lighttpd/lighttpd.conf
COPY files/ /var/www/localhost/htdocs/cgi-bin/
RUN chmod +x /var/www/localhost/htdocs/cgi-bin/*.sh

RUN mkdir -p /var/lib/lighttpd \
    && chown -R lighttpd:lighttpd /var/lib/lighttpd



EXPOSE 8080
CMD ["lighttpd", "-D", "-f", "/etc/lighttpd/lighttpd.conf"]

