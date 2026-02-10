import os
import sys

# Add text_peeler to the path so tests can import modules the same way the extractors do
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "text_peeler"))
