(lang dune 3.16)

(cram enable)

(using menhir 3.0)

(name vivace)

(generate_opam_files true)

(license CC0-1.0)

(source
 (github majodali/vivace))

(package
 (name vivace)
 (synopsis "A prototype of Vivace: meta-modelling, mappings and search")
 (depends
  (ocaml
   (>= 5.3))
  menhir
  (alcotest :with-test)))
