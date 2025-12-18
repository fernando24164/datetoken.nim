import std/strutils
import ./types

proc nextToken*(p: var Parser): Token =
  if p.pos >= p.input.len:
    return Token(kind: ttEof)

  let currentChar = p.input[p.pos]
  
  if currentChar == 'n' and p.pos + 2 < p.input.len and p.input[p.pos..p.pos+2] == "now":
    p.pos += 3
    return Token(kind: ttNow)
  
  case currentChar
  of '+': 
    p.pos.inc
    return Token(kind: ttPlus)
  of '-': 
    p.pos.inc
    return Token(kind: ttMinus)
  of '/': 
    p.pos.inc
    return Token(kind: ttSnapStart)
  of '@': 
    p.pos.inc
    return Token(kind: ttSnapEnd)
  of '0'..'9':
    var numStr = ""
    while p.pos < p.input.len and p.input[p.pos] in {'0'..'9'}:
      numStr.add p.input[p.pos]
      p.pos.inc
    return Token(kind: ttNumber, numVal: parseInt(numStr))
  else:

    
    let c = p.input[p.pos]
    var unit = uNone
    var advance = 1
    
    case c
    of 's': unit = uSecond
    of 'm': unit = uMinute
    of 'h': unit = uHour
    of 'd': unit = uDay
    of 'w': unit = uWeek
    of 'M': unit = uMonth
    of 'Y': unit = uYear
    of 'b':
       if p.pos + 1 < p.input.len and p.input[p.pos+1] == 'w':
         unit = uBusinessWeek
         advance = 2
       else:
         raise newException(DateTokenError, "Unknown unit starting with 'b' at " & $p.pos)
    of 'Q':
       if p.pos + 1 < p.input.len and p.input[p.pos+1] in {'1'..'4'}:
         case p.input[p.pos+1]
         of '1': unit = uQ1
         of '2': unit = uQ2
         of '3': unit = uQ3
         of '4': unit = uQ4
         else: discard
         advance = 2
       else:
         unit = uQuarter
         advance = 1
    else:
       raise newException(DateTokenError, "Unknown unit char at " & $p.pos & ": " & c)
       
    p.pos += advance
    return Token(kind: ttUnit, unit: unit)
