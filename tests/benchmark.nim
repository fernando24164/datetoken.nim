import times, strutils, ../src/datetoken

proc main() =
  let start = cpuTime()
  let runs = 100_000
  let t = "now-1w@bw"
  let nowDt = now()
  
  for i in 1..runs:
    discard evaluate(t, nowDt)
    
  let duration = cpuTime() - start
  echo "Benchmark Round 2 '", t, "' x ", runs, " runs: ", duration, " seconds"

main()
