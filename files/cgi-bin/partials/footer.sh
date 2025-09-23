#!/bin/sh
. /var/www/localhost/htdocs/cgi-bin/partials/variables.sh
cat <<HTML
<footer role="contentinfo" aria-label="Site footer">
  <p>
    powered by
    <a href="https://www.alpinelinux.org/">alpine</a>,
    <a href="https://busybox.net/">busybox</a>,
    <a href="https://redmine.lighttpd.net/projects/lighttpd/wiki/Mod_cgi">lighttpd</a>,
    <a href="https://linux.die.net/man/8/iptables">iptables</a>,
    <a href="https://sqlite.org/">sqlite3</a>,
    <a href="https://en.wikipedia.org/wiki/Gzip">gzip</a>
  </p>
  <p>
    code licensed under <a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0</a> |
    <a href="https://github.com/KrzysztofMarciniak/busybox-crud-website">source</a>
  </p>
  <p>js-free, accessible, high contrast & fast</p>
  <p><a href="$TOR_FOOTER">tor</a> / <a href="$I2P_FOOTER">i2p</a></p>
</footer>
</body>
</html>
HTML
