import std/times
import ./types
import ./lexer
import ./utils

proc evaluate*(input: string, startAt: DateTime): DateTime =
  var p = Parser(input: input, pos: 0)
  var current = startAt
  

  let first = p.nextToken()
  if first.kind != ttNow:
    raise newException(DateTokenError, "Token must start with 'now'")


  while true:
    let op = p.nextToken()
    if op.kind == ttEof:
      break
    
    case op.kind
    of ttPlus, ttMinus:
      var count = 1
      var unitToken: Token
      
      let nextTok = p.nextToken()
      if nextTok.kind == ttNumber:
        count = nextTok.numVal
        unitToken = p.nextToken()
      else:
        unitToken = nextTok
      
      if unitToken.kind != ttUnit:
         raise newException(DateTokenError, "Expected unit after operator")
      
      let sign = if op.kind == ttPlus: 1 else: -1
      
      case unitToken.unit
      of uSecond: current = current + initDuration(seconds = count * sign)
      of uMinute: current = current + initDuration(minutes = count * sign)
      of uHour: current = current + initDuration(hours = count * sign)
      of uDay: current = current + initDuration(days = count * sign)
      of uWeek: current = current + initDuration(weeks = count * sign)
      of uMonth: current = current + initTimeInterval(months = count * sign)
      of uYear: current = current + initTimeInterval(years = count * sign)
      of uQuarter: current = current + initTimeInterval(months = count * 3 * sign)
      of uBusinessWeek: current = current.addBusinessDays(count * 5 * sign)
      else:

        if unitToken.unit in {uQ1, uQ2, uQ3, uQ4}:
           current = current + initTimeInterval(months = count * 3 * sign)
        else:
           raise newException(DateTokenError, "Unsupported unit for arithmetic: " & $unitToken.unit)

    of ttSnapStart, ttSnapEnd:
      let unitToken = p.nextToken()
      if unitToken.kind != ttUnit:
        raise newException(DateTokenError, "Expected unit after snap operator")
      
      let isStart = op.kind == ttSnapStart
      
      case unitToken.unit
      of uSecond: 
        current = dateTime(current.year, current.month, current.monthday, current.hour, current.minute, current.second, 0, current.timezone)
        if not isStart: current = current + initDuration(seconds=1) - initDuration(nanoseconds=1)
      of uMinute:
        current = dateTime(current.year, current.month, current.monthday, current.hour, current.minute, 0, 0, current.timezone)
        if not isStart: current = current + initDuration(minutes=1) - initDuration(seconds=1)
      of uHour:
        current = dateTime(current.year, current.month, current.monthday, current.hour, 0, 0, 0, current.timezone)
        if not isStart: current = current + initDuration(hours=1) - initDuration(seconds=1)
      of uDay: 
        current = dateTime(current.year, current.month, current.monthday, 0, 0, 0, 0, current.timezone)
        if not isStart: current = current + initDuration(days=1) - initDuration(seconds=1)
      of uWeek:

        var d = current
        let dayOrd = d.weekday.ord
        d = d - initDuration(days=dayOrd)
        current = dateTime(d.year, d.month, d.monthday, 0, 0, 0, 0, d.timezone)
        if not isStart: current = current + initDuration(weeks=1) - initDuration(seconds=1)
      
      of uBusinessWeek:
        if isStart:
          current = startOfBusinessWeek(current)
          current = dateTime(current.year, current.month, current.monthday, 0, 0, 0, 0, current.timezone)
        else:
          current = endOfBusinessWeek(current)
          current = dateTime(current.year, current.month, current.monthday, 0, 0, 0, 0, current.timezone) + initDuration(days=1) - initDuration(seconds=1)

      of uMonth:
        current = dateTime(current.year, current.month, 1, 0, 0, 0, 0, current.timezone)
        if not isStart: current = current + initTimeInterval(months=1) - initDuration(seconds=1)
      
      of uYear:
        current = dateTime(current.year, mJan, 1, 0, 0, 0, 0, current.timezone)
        if not isStart: current = current + initTimeInterval(years=1) - initDuration(seconds=1)

      of uQuarter:
        current = startOfQuarter(current)
        if not isStart: current = endOfQuarter(current)
        
      of uQ1:
        current = startOfQuarter(current, 1)
        if not isStart: current = endOfQuarter(current, 1)
      of uQ2:
        current = startOfQuarter(current, 2)
        if not isStart: current = endOfQuarter(current, 2)
      of uQ3:
        current = startOfQuarter(current, 3)
        if not isStart: current = endOfQuarter(current, 3)
      of uQ4:
        current = startOfQuarter(current, 4)
        if not isStart: current = endOfQuarter(current, 4)
        
      else:
        raise newException(DateTokenError, "Unsupported unit for snap: " & $unitToken.unit)
        
    else: 
       raise newException(DateTokenError, "Unexpected token in arithmetic loop")

  return current


proc testEvaluate*(token: string, fixedNow: DateTime): string = 

  return $evaluate(token, fixedNow)
