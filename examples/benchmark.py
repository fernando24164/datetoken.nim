import timeit
import datetime
import sys
import os
import importlib.util

# Import the installed python library (function is in utils)
from datetoken.utils import token_to_date as py_token_to_date

# Load local nim library explicitly
# We moved it to local_lib/datetoken.so to avoid name conflict in sys.path
nim_lib_path = os.path.abspath("local_lib/datetoken.so")
# MUST use "datetoken" here so it looks for PyInit_datetoken
spec = importlib.util.spec_from_file_location("datetoken", nim_lib_path)
nim_datetoken = importlib.util.module_from_spec(spec)
# Register as nim_datetoken so we can import it by that name in SETUP
sys.modules["nim_datetoken"] = nim_datetoken
spec.loader.exec_module(nim_datetoken)

def benchmark():
    print("Starting Benchmark: Nim Datetoken vs Python Datetoken")
    print("=" * 60)
    
    SETUP = """
from datetoken.utils import token_to_date as py_token_to_date
import sys
import nim_datetoken
    """

    test_cases = [
        ("now", "Simple 'now'"),
        ("now-1d", "Arithmetic 'now-1d'"),
        ("now/d", "Snap 'now/d'"),
        ("now-1w@bw", "Complex 'now-1w@bw'"),
    ]

    # Verify correctness first (sanity check)
    print("Verifying correctness...")
    try:
        t1 = py_token_to_date("now-1d")
        t2 = nim_datetoken.datetoken("now-1d")
        
        # Normalize timezones: make t1 naive if t2 is naive, or convert both to UTC
        if t1.tzinfo and not t2.tzinfo:
            t1 = t1.replace(tzinfo=None)
        elif not t1.tzinfo and t2.tzinfo:
            t2 = t2.replace(tzinfo=None)
            
        # Allow small difference due to execution time
        diff = abs((t1 - t2).total_seconds())
        if diff > 1.0:
            print(f"WARNING: Output mismatch! Py: {t1}, Nim: {t2}, Diff: {diff}s")
        else:
            print("Sanity check passed.")
    except Exception as e:
        print(f"Sanity check failed with error: {e}")
        # Proceeding might be dangerous but let's see errors
    print("-" * 60)

    print("-" * 60)

    # Number of executions
    N = 100000

    results = []

    for token, desc in test_cases:
        print(f"Benchmarking: {desc} ({token})")
        
        # Benchmark Python lib
        stmt_py = f'py_token_to_date("{token}")'
        t_py = timeit.timeit(stmt_py, setup=SETUP, number=N)
        
        # Benchmark Nim lib
        stmt_nim = f'nim_datetoken.datetoken("{token}")'
        t_nim = timeit.timeit(stmt_nim, setup=SETUP, number=N)
        
        # Calculate improvement
        # If t_nim is smaller, it's faster. Speedup = t_py / t_nim
        speedup = t_py / t_nim if t_nim > 0 else 0
        
        results.append({
            "test": desc,
            "py_time": t_py,
            "nim_time": t_nim,
            "speedup": speedup
        })
        
        print(f"  Python: {t_py:.4f} s")
        print(f"  Nim:    {t_nim:.4f} s")
        print(f"  Factor: {speedup:.2f}x faster")
        print("-" * 40)

    print("\nSummary Table")
    print("=" * 60)
    print(f"{'Test Case':<25} | {'Python (s)':<10} | {'Nim (s)':<10} | {'Speedup':<10}")
    print("-" * 60)
    for r in results:
        print(f"{r['test']:<25} | {r['py_time']:<10.4f} | {r['nim_time']:<10.4f} | {r['speedup']:<9.2f}x")
    print("=" * 60)

if __name__ == "__main__":
    benchmark()
