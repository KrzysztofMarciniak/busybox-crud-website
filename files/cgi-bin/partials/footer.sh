#!/bin/sh

cat <<HTML
<footer role="contentinfo" aria-label="Site footer">
  <p>
    powered by
    <a href="https://www.alpinelinux.org/">alpine</a>,
    <a href="https://busybox.net/">busybox</a>,
    <a href="https://redmine.lighttpd.net/projects/lighttpd/wiki/Mod_cgi">lighttpd</a>,
    <a href="https://linux.die.net/man/8/iptables">iptables</a>,
    <a href="https://en.wikipedia.org/wiki/Gzip">gzip</a>
  </p>
  <p>
    code licensed under <a href="https://www.gnu.org/licenses/agpl-3.0.html">AGPL-3.0</a> |  
    <a href="https://github.com/KrzysztofMarciniak/website">source</a>
  </p>
  <p>javascript-free, accessible, high contrast & fast</p>
  <p><a href="http://torlink.onion">tor</a> / <a href="http://i2plink.i2p">i2p</a></p>
</footer>
</body>
</html>
HTML

