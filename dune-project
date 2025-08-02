(lang dune 3.0)

(name tsdl_snake)
(version 0.1.0)

(generate_opam_files true)

(source (github your-username/tsdl_snake))
(license MIT)
(authors "Your Name")
(maintainers "your.email@example.com")

(package
 (name tsdl_snake)
 (synopsis "A snake game implemented using OCaml and tsdl")
 (description "A classic snake game with SDL2 graphics, written in OCaml")
 (depends
  ocaml
  dune
  tsdl
  (tsdl-ttf :with-test)))