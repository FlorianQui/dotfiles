
; ---
; Appended by dotfiles packages/lang/rust.nix to Helix's Rust highlights.
; Later patterns win, so these give the tokens the blend theme makes bold a
; scope of their own.
; ---

"pub" @keyword.pub
"const" @keyword.storage.modifier.const
"type" @keyword.storage.type.alias
(mutable_specifier) @keyword.storage.modifier.mut
(reference_type "&" @keyword.storage.modifier.ref)
(self_parameter "&" @keyword.storage.modifier.ref)
(lifetime
  "'" @label.lifetime
  (identifier) @label.lifetime)
(pointer_type "*" @operator.pointer)
