import std/times
import nimpy
import datetoken/[evaluator, types]

export evaluator
export types



var pyDateConstructor: PyObject

proc datetoken*(token: string): PyObject {.exportpy.} =
  try:
    if pyDateConstructor.isNil:
      let m = pyImport("datetime")
      pyDateConstructor = m.datetime
      
    let dt = evaluate(token, now())
    return pyDateConstructor.callObject(
      dt.year, 
      dt.month.int, 
      dt.monthday, 
      dt.hour, 
      dt.minute, 
      dt.second, 
      dt.nanosecond div 1000
    )
  except Exception as e:
    raise e
