FROM nimlang/nim:2.0.2

RUN apt-get update && apt-get install -y \
    python3 \
    python3-dev \
    && rm -rf /var/lib/apt/lists/*

COPY datetoken.nimble .

RUN nimble install -d -y

WORKDIR /app
COPY . .

CMD ["nim", "c", "-r", "tests/test_datetoken.nim"]
