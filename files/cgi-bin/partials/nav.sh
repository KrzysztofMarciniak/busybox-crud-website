#!/bin/sh
# nav.sh — minimal pure-CSS nav. Set ACTIVE to the path (e.g. "/","/projects") before sourcing.

ACTIVE="${ACTIVE:-/}"

is() {
  [ "$ACTIVE" = "$1" ] && printf ' class="active"'
}

cat <<HTML
<nav aria-label="Main navigation">
<style>
/* Minimal, dependency-free nav */
.nav { display:flex; gap:0.75rem; align-items:center; flex-wrap:wrap; padding:0; margin:0; list-style:none; font-family:system-ui, -apple-system, "Segoe UI", Roboto, Arial; }
.nav a { display:inline-block; padding:0.35rem 0.6rem; text-decoration:none; color:inherit; border-radius:6px; transition:background .12s, color .12s; }
.nav a:hover, .nav a:focus { background:rgba(0,0,0,0.05); outline: none; }
.nav .active { font-weight:700; box-shadow: inset 0 -2px 0 currentColor; }
@media (max-width:420px){ .nav { gap:0.5rem; } .nav a{ padding:0.3rem 0.45rem; } }
</style>

<ul class="nav" role="menubar">
  <li role="none"><a role="menuitem" href="/"$(is /)>Home</a></li>
  <li role="none"><a role="menuitem" href="/projects"$(is /projects)>Projects</a></li>
  <li role="none"><a role="menuitem" href="/blog"$(is /blog)>Blog</a></li>
  <li role="none"><a role="menuitem" href="/contact"$(is /contact)>Contact</a></li>
</ul>
</nav>
HTML

