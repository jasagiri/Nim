discard """
  cmd: "nim check --warningAsError:UnreachableCode $file"
  action: "reject"
  nimout: '''
tunreachable.nim(27, 3) Error: unreachable code after 'return' statement or '{.noReturn.}' proc [UnreachableCode]
tunreachable.nim(34, 3) Error: unreachable code after 'return' statement or '{.noReturn.}' proc [UnreachableCode]
tunreachable.nim(43, 3) Error: unreachable code after 'return' statement or '{.noReturn.}' proc [UnreachableCode]
tunreachable.nim(66, 5) Error: unreachable code after 'return' statement or '{.noReturn.}' proc [UnreachableCode]
tunreachable.nim(78, 5) Error: unreachable code after 'return' statement or '{.noReturn.}' proc [UnreachableCode]
tunreachable.nim(87, 10) Error: unreachable: 'MyErr' is a subtype of 'ValueError', which an earlier branch catches [UnreachableCode]
'''
"""
  
# bug #9839
template myquit1():untyped=
  ## foo
  quit(1)
template myquit2():untyped=
  echo 123
  myquit1()

proc main1()=

  # BUG: uncommenting this doesn't give `Error: unreachable statement`
  myquit2()

  echo "after"

main1()

proc main2() =
  myquit1()

  echo "after"

main2()

proc main3() =
  if true:
    return
  else:
    return
  echo "after"

main3()


block:
  # Cases like strings are not checked for exhaustiveness unless they have an else
  proc main4(x: string) =
    case x
    of "a":
      return
    # reachable
    echo "after"

  main4("a")

  proc main5(x: string) =
    case x
    of "a":
      return
    else:
      return
    # unreachable
    echo "after"

  main5("a")

block:
  # In this case no else is needed because it's exhaustive
  proc exhaustive(x: bool) =
    case x
    of true:
      return
    of false:
      return
    echo "after"

  exhaustive(true)

# bug #26812: a branch for a subtype after a branch for its base type never runs
type MyErr = object of ValueError
proc main5() =
  try: discard
  except ValueError: discard
  except MyErr: discard
  try: discard
  except ValueError, MyErr: discard # one branch: redundant, not unreachable
  try: discard
  except MyErr: discard # subtype first: reachable
  except ValueError: discard
main5()
