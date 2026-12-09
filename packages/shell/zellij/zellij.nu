# Only for an interactive shell: `nu -l -c …` also loads config.nu, and a
# script or tool running it must not get a Zellij session.
def start_zellij [] {
  if $nu.is-interactive and 'ZELLIJ' not-in ($env | columns) {
    if 'ZELLIJ_AUTO_ATTACH' in ($env | columns) and $env.ZELLIJ_AUTO_ATTACH == 'true' {
      zellij attach --create main
    } else {
      zellij
    }

    if 'ZELLIJ_AUTO_EXIT' in ($env | columns) and $env.ZELLIJ_AUTO_EXIT == 'true' {
      exit
    }
  }
}
