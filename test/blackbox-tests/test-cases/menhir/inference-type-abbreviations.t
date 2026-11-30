Menhir inference must print type abbreviations from sibling modules by name.
Unfolding them is usually just verbose, but recursive polymorphic variants
unfold into [as 'a] binders. With --table, Menhir pastes the inferred types
into annotations inside a single toplevel definition, where these type
variables are shared, so the generated parser fails to typecheck.

  $ make_menhir_project 3.25 3.0
  $ cat >dune <<'EOF'
  > (library (name foo))
  > (menhir (modules parser))
  > EOF

A handwritten library main module makes Dune generate a guarded alias Foo__.

  $ echo 'module Parser = Parser' >foo.ml

Two recursive polymorphic variants, used as the types of two nonterminals.

  $ cat >ast.ml <<'EOF'
  > type tree = [ `Leaf | `Node of tree * tree ]
  > type list_ = [ `Nil | `Cons of int * list_ ]
  > EOF
  $ cat >parser.mly <<'EOF'
  > %token A B EOF
  > %start <Ast.tree * Ast.list_> main
  > %type <Ast.tree> tree
  > %type <Ast.list_> list_
  > %%
  > main: t=tree l=list_ EOF { (t, l) }
  > tree: A { `Leaf }
  > list_: B { `Nil }
  > EOF

  $ dune build foo.cma
  $ cat _build/default/parser__mock.mli.inferred
  type token = EOF | B | A
  val menhir_begin_marker : int
  val xv_tree : [ `Leaf | `Node of 'a * 'a ] as 'a
  val xv_main :
    ([ `Leaf | `Node of 'a * 'a ] as 'a) * ([ `Cons of int * 'b | `Nil ] as 'b)
  val xv_list_ : [ `Cons of int * 'a | `Nil ] as 'a
  val menhir_end_marker : int
