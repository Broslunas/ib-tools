# Autocompletado (Tab) para los comandos de ib-tools. Se carga desde ~/.bashrc.
_ib_opciones() {
  local cur="${COMP_WORDS[COMP_CWORD]}" opts="$1"
  COMPREPLY=($(compgen -W "$opts" -- "$cur"))
}
_ib_genmake()  { _ib_opciones "-y -h"; }
_ib_nuevo()    { _ib_opciones "-y -h"; }
_ib_config()   { _ib_opciones "--ver --show --ruta --path -h"; }
_ib_update()   { _ib_opciones "--version --force -h"; }
_ib_unsyncc()  { _ib_opciones "-h --help"; COMPREPLY+=( $(compgen -f -X '!*.@(cc|h)' -- "${COMP_WORDS[COMP_CWORD]}") ); }
_ib_estilo() {
  local cur="${COMP_WORDS[COMP_CWORD]}"
  if [[ "$cur" == -* ]]; then
    COMPREPLY=($(compgen -W "-f -q --sin-color -h" -- "$cur"))
  else
    COMPREPLY=($(compgen -f -X '!*.@(cc|h)' -- "$cur"))
  fi
}
_ib_synch() { _ib_opciones "-h --help"; COMPREPLY+=( $(compgen -f -X '!*.cc' -- "${COMP_WORDS[COMP_CWORD]}") ); }
_ib_syncc() { _ib_opciones "-h --help"; COMPREPLY+=( $(compgen -f -X '!*.h' -- "${COMP_WORDS[COMP_CWORD]}") ); }
complete -F _ib_genmake genmake
complete -F _ib_nuevo nuevo
complete -F _ib_config ib-config
complete -F _ib_update ib-update
complete -F _ib_estilo estilo
complete -F _ib_synch synch
complete -F _ib_syncc syncc
complete -F _ib_unsyncc unsyncc
