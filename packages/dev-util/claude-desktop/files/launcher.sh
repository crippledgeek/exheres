#!/usr/bin/env bash
# Launcher for dev-util/claude-desktop.
# The install path below is substituted at build time.
#
# The application is started in a NEW SESSION, and that is the whole purpose of
# this file. Claude Desktop resolves the user's environment by spawning
#
#     $SHELL -l -i -c <script>
#
# and that spawn carries no detached flag, so the child inherits both this
# process's controlling terminal and its process group. When bash starts
# interactively and finds it is not the foreground process group, its
# initialize_job_control sends SIGTTIN to its OWN process group and loops,
# waiting to be brought to the foreground. Nothing ever brings it there.
#
# On a session started with startx from a virtual terminal, the entire desktop
# shares one background process group on that terminal, so that single signal
# stops the window manager, the panel, the session manager and everything else
# in the group. The application appears to hang; in fact the desktop is
# suspended, and the log shows a clean startup with nothing after it.
#
# setsid removes the controlling terminal entirely, so the interactive shell
# finds no terminal, skips job control and signals nothing. Under a display
# manager there is no controlling terminal to inherit and this changes nothing,
# so the launcher is correct in both cases rather than a workaround for one.
#
# Measured on 31 Dec 2026 on a startx session: without this, launching the
# application stopped 23 processes including xfwm4, xfce4-panel, xfdesktop and
# xfce4-session. With it, the application runs with no controlling terminal and
# nothing is stopped.
#
# This is upstream's bug rather than a packaging problem, and the application
# bundle uses detached spawns in 52 other places, so the omission looks like an
# oversight. If upstream detaches that call the launcher becomes redundant and
# can go.
exec setsid --fork @@DESTDIR@@/claude-desktop "$@"
