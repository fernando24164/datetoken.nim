type
  TokenType* = enum
    ttNow, ttPlus, ttMinus, ttSnapStart, ttSnapEnd, ttNumber, ttUnit, ttEof

  Unit* = enum
    uNone,
    uSecond, uMinute, uHour, uDay, uWeek, uBusinessWeek,
    uMonth, uYear, uQuarter,
    uQ1, uQ2, uQ3, uQ4

  Token* = object
    kind*: TokenType

    unit*: Unit 
    numVal*: int

  Parser* = object
    input*: string
    pos*: int

  DateTokenError* = object of ValueError
