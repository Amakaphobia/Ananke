fuck() {
    local cmd
    cmd=$(fc -ln -1) || return 1
    # History may skip commands starting with a space. Review before running.
    print -rz -- "sudo $cmd"
}
