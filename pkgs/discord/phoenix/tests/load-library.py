#!/usr/bin/env -S uv run --python 3.14 --script
"""Resolve a Phoenix runtime's native dependencies without starting Phoenix"""

import argparse
import ctypes
import os

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("library")
    args = parser.parse_args()
    ctypes.CDLL(args.library, mode=os.RTLD_NOW)
