(require "grove/grove.scm")
(require "helix/keymaps.scm")

(grove-start!
  #:icons #t
  #:guides #t
  #:side 'left
  #:width 32
  #:visibility 'focused)

(keymap (global)
  (normal
    (space
      (e ":grove-focus!")
      (E ":grove-visibility-toggle!"))))
