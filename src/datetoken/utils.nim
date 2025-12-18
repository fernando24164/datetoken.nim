import std/times
import ./types

proc addBusinessDays*(dt: DateTime, days: int): DateTime =

  if days == 0: return dt
  
  let weeks = days div 5
  let remainder = days mod 5
  
  var res = dt + initDuration(weeks = weeks)
  

  var r = remainder
  let step = if days > 0: 1 else: -1
  

  while r != 0:
    res = res + initDuration(days = step)
    if res.weekday in {dSat, dSun}:
       continue
    r -= step
    
  return res

proc startOfBusinessWeek*(dt: DateTime): DateTime =

  let daysToSubtract = dt.weekday.ord 
  return dt - initDuration(days = daysToSubtract)
    
proc endOfBusinessWeek*(dt: DateTime): DateTime =

  
  let wd = dt.weekday
  var daysToAdd = 0
  if wd == dSat: daysToAdd = -1
  elif wd == dSun: daysToAdd = -2
  else: daysToAdd = 4 - wd.ord
  
  return dt + initDuration(days = daysToAdd)

proc getQuarter*(dt: DateTime): int =
  case dt.month
  of mJan, mFeb, mMar: 1
  of mApr, mMay, mJun: 2
  of mJul, mAug, mSep: 3
  of mOct, mNov, mDec: 4

proc startOfQuarter*(dt: DateTime, q: int = 0): DateTime =

  var targetQ = if q == 0: dt.getQuarter else: q
  
  var startMonth: Month
  case targetQ
  of 1: startMonth = mJan
  of 2: startMonth = mApr
  of 3: startMonth = mJul
  of 4: startMonth = mOct
  else: raise newException(DateTokenError, "Invalid quarter: " & $targetQ)


  return dateTime(dt.year, startMonth, 1, 0, 0, 0, 0, dt.timezone)

proc endOfQuarter*(dt: DateTime, q: int = 0): DateTime =
  var targetQ = if q == 0: dt.getQuarter else: q
  var start = startOfQuarter(dt, targetQ)
  return start + initTimeInterval(months=3) - initDuration(seconds=1)
