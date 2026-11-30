#!/bin/bash

set -e

cd "$HOME/semantic-search"

exec .venv/bin/python summarizer.py
