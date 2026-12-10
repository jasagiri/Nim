# debug-only (never PR'd): the importcpp threadvar part of ttlsemulation, split by type
type Foo2 {.cppNonPod, importcpp: "Foo2", header: "mtlsemulation.h".} = object
  x: cint
type Foo3 {.cppNonPod, importcpp: "Foo3", header: "mtlsemulation.h".} = object
  x: cint
var ctorCalls {.importcpp, header: "mtlsemulation.h".}: cint
var dtorCalls {.importcpp, header: "mtlsemulation.h".}: cint

proc sub(i: int) =
  when defined(useFoo2):
    var g2 {.threadvar.}: Foo2
    discard g2
  when defined(useFoo3):
    var g3 {.threadvar.}: Foo3
    g3.x.inc
  echo "sub ", i, " ctor=", ctorCalls, " dtor=", dtorCalls

for i in 0..<3: sub(i)
echo "main done"
