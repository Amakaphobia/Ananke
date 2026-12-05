# Sourced by nyx's Bash initrd service with the Btrfs top level mounted.
prune_rotated_roots() {
  local archive_dir=$1 cutoff=$2 entry name retired_at

  for entry in "$archive_dir"/rotated-*; do
    [[ -d "$entry" && ! -L "$entry" ]] || continue
    name=${entry##*/}
    [[ $name =~ ^rotated-([1-9][0-9]{0,9})-([0-9]+)$ ]] || continue
    retired_at=${BASH_REMATCH[1]}
    ((retired_at < cutoff)) || continue

    if ! btrfs subvolume show "$entry" >/dev/null; then
      printf 'root-reset: skipping unverified archive %s\n' "$entry" >&2
      continue
    fi
    if ! btrfs subvolume delete --recursive "$entry"; then
      printf 'root-reset: could not fully prune %s\n' "$entry" >&2
    fi
  done
  return 0
}

# Space from an expired root can still be pending after the delete returns.
rotate_root_with_retry() {
  local top=$1
  shift
  "$@" && return 0
  printf 'root-reset: waiting for pending Btrfs deletions before retrying %s\n' "$1" >&2
  btrfs subvolume sync "$top" || return 1
  "$@"
}

rotate_root() {
  local top=$1 now=$2
  local root="$top/root" archive_dir="$top/old_roots" destination suffix=0

  if [[ ! $now =~ ^[1-9][0-9]{0,9}$ || -L "$archive_dir" || -L "$root" ]]; then
    printf 'root-reset: invalid timestamp or symlink at root/archive path\n' >&2
    return 1
  fi
  if [[ -e "$root" ]]; then
    btrfs subvolume show "$root" >/dev/null || return 1
  fi
  mkdir -p -- "$archive_dir" || return 1
  prune_rotated_roots "$archive_dir" "$((now - 7 * 86400))"

  if [[ ! -e "$root" ]]; then
    rotate_root_with_retry "$top" btrfs subvolume create "$root"
    return $?
  fi

  destination="$archive_dir/rotated-$now-$suffix"
  while [[ -e "$destination" || -L "$destination" ]]; do
    suffix=$((suffix + 1))
    destination="$archive_dir/rotated-$now-$suffix"
  done

  # Before the exchange, root still names the previous boot's subvolume.
  # After it, destination names that subvolume and root names the empty one.
  rotate_root_with_retry "$top" btrfs subvolume create "$destination" || return 1
  rotate_root_with_retry "$top" mv --exchange --no-copy -T -- "$root" "$destination"
}
