default_host := env("CODE_REMOTE_HOST", "")
repo_depth := env("CODE_REMOTE_REPO_DEPTH", "2")

remote host=default_host:
  #!/usr/bin/env sh
  set -eu
  host="{{ host }}"
  if [ -z "$host" ]; then
    gum style --foreground 1 "Pass a host or set CODE_REMOTE_HOST."
    exit 1
  fi
  find_repos='cd && find . -maxdepth "$1" -name ".*" ! -name . ! -name .git -prune -o -path "./*/.git" -print | sed "s|^\.|$PWD|; s|/\.git$||" | sort'
  repos="$(gum spin --show-stdout --show-error --title "Finding git repos on $host..." -- ssh "$host" sh -c "'$find_repos'" _ "$(({{ repo_depth }} + 1))")"
  if [ -z "$repos" ]; then
    gum style --foreground 3 "No git repos within depth {{ repo_depth }} of ~ on $host."
    exit 0
  fi
  selected="$(printf '%s\n' "$repos" | gum filter --header "Open a repo on $host")"
  [ -n "$selected" ]
  code --remote "ssh-remote+$host" "$selected"
