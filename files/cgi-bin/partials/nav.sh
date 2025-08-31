#!/bin/sh
# nav.sh — minimal pure-CSS nav. Set ACTIVE to the path (e.g. "/","/projects") before sourcing.

ACTIVE="${ACTIVE:-/}"

is() {
  [ "$ACTIVE" = "$1" ] && printf ' class="active"'
}

cat <<HTML
<nav aria-label="Main navigation">
<ul class="nav" role="menubar">
  <li role="none"><a role="menuitem" href="/"$(is /)>Home</a></li>
  <li role="none"><a role="menuitem" href="/projects"$(is /projects)>Projects</a></li>
  <li role="none"><a role="menuitem" href="/blog"$(is /blog)>Blog</a></li>
  <li role="none"><a role="menuitem" href="/contact"$(is /contact)>Contact</a></li>
</ul>
</nav>
HTML

