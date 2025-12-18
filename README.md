# 📅 Datetoken (Nim implementation)

**Datetoken** is a test to check the implementation in Nim language and compile to Python to check the performance with the original implementation in Python [datetoken original](https://pypi.org/project/datetoken/). Original develop by [sonirico](https://github.com/sonirico/datetoken.py). It lets you express complex date arithmetic in a readable, string-based format. Based in Elasticsearch dsl date functions and operators [ElasticSearch docs](https://www.elastic.co/docs/reference/query-languages/sql/sql-functions-datetime)

---

## 🚀 Usage

```python
import datetoken

print(datetoken('now'))           # Right now
print(datetoken('now-d/d'))       # Start of yesterday  
print(datetoken('now-d@d'))       # End of yesterday

print(datetoken('now-w/bw'))      # Start of last business week
print(datetoken('now/Q'))         # Start of current quarter
print(datetoken('now-1M/M'))      # Start of last month

print(datetoken('now-1w+3d-6h'))  # Last week + 3 days - 6 hours
print(datetoken('now/Y+Q2/Q2'))   # Start of Q2 this year
```

---

## 🛠️ Development & Testing

### Prerequisites
- [Nim](https://nim-lang.org/) (2.0.2+)
- Python 3+
- `nimpy` nimble package

```bash
nimble install nimpy
```

### Run Nim Tests 🟢
Verify the core logic natively in Nim (super fast).

```bash
nim c -r tests/test_datetoken.nim
```

### Run Python Tests 🐍
Verify the Python bindings working in your environment.

1. **Build** the library (see below).
2. **Run** the test script:
## Performance

We benchmarked this Nim-based implementation against the pure Python `datetoken` library (v0.0.6).

**Test Environment**: Linux, Python 3.13, Release Build (`-d:release`)

| Test Case | Python (s) | Nim (s) | Speedup |
| :--- | :--- | :--- | :--- |
| Simple 'now' | 0.3525 | 0.1574 | **2.24x** |
| Arithmetic 'now-1d' | 0.5249 | 0.2519 | **2.08x** |
| Snap 'now/d' | 0.4313 | 0.3382 | **1.28x** |
| Complex 'now-1w@bw' | 0.7083 | 0.6733 | **1.05x** |

*Note: Benchmarks run with `timeit` (100,000 passes). Results may vary based on system load.*

---

## 📦 Building for Your System

To use this in Python, you need to compile the Nim code into a shared object file (`.so` on Linux/Mac, `.pyd` on Windows) that Python can import.

### 🐧 Linux & 🍎 macOS

```bash
nim c --app:lib --out:datetoken.so src/datetoken.nim
```
*Result: `datetoken.so`*

### 🪟 Windows

```bash
nim c --app:lib --out:datetoken.pyd src/datetoken.nim
```
*Result: `datetoken.pyd`*

### ⚠️ Important Note on Flags
For maximum performance and smaller binary size, add `-d:release`:
```bash
nim c -d:release --app:lib --out:datetoken.so src/datetoken.nim
```

---

## 💿 Installation

Currently, `datetoken` is a drop-in binary. 

1. **Build** the file for your OS (`.so` or `.pyd`).
2. **Place** it in your project directory OR in your Python `site-packages` folder.
3. `import datetoken` and enjoy!

---

## 🙏 Acknowledgments

Original implementation by [sonirico](https://github.com/sonirico/datetoken.py)
