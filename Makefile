.PHONY: all install lock update clean

all: lock install

lock:
	poetry lock

install:
	poetry install

update:
	poetry update

clean:
	rm -rf .venv __pycache__ dist
