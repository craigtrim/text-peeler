"""Tests for output_utils formatting functions."""

import io
import json

from output_utils import write_txt, write_json, write_md, write_csv_rows, write_output


class TestWriteTxt:
    def test_single_page(self):
        buf = io.StringIO()
        write_txt([{"page": 1, "text": "hello world"}], out=buf)
        result = buf.getvalue()
        assert "--- Page 1 ---" in result
        assert "hello world" in result

    def test_multiple_pages(self):
        buf = io.StringIO()
        pages = [
            {"page": 1, "text": "first"},
            {"page": 2, "text": "second"},
        ]
        write_txt(pages, out=buf)
        result = buf.getvalue()
        assert "--- Page 1 ---" in result
        assert "--- Page 2 ---" in result
        assert "first" in result
        assert "second" in result

    def test_empty_pages(self):
        buf = io.StringIO()
        write_txt([], out=buf)
        assert buf.getvalue() == ""


class TestWriteJson:
    def test_dict(self):
        buf = io.StringIO()
        data = {"key": "value", "count": 42}
        write_json(data, out=buf)
        parsed = json.loads(buf.getvalue())
        assert parsed == data

    def test_list(self):
        buf = io.StringIO()
        data = [{"page": 1, "text": "hello"}]
        write_json(data, out=buf)
        parsed = json.loads(buf.getvalue())
        assert parsed == data

    def test_unicode(self):
        buf = io.StringIO()
        data = {"text": "caf\u00e9 na\u00efve"}
        write_json(data, out=buf)
        assert "caf\u00e9" in buf.getvalue()
        assert "\\u" not in buf.getvalue()


class TestWriteMd:
    def test_single_page(self):
        buf = io.StringIO()
        write_md([{"page": 1, "text": "hello world"}], out=buf)
        result = buf.getvalue()
        assert "## Page 1" in result
        assert "hello world" in result

    def test_multiple_pages(self):
        buf = io.StringIO()
        pages = [
            {"page": 1, "text": "first"},
            {"page": 2, "text": "second"},
        ]
        write_md(pages, out=buf)
        result = buf.getvalue()
        assert result.count("## Page") == 2


class TestWriteCsvRows:
    def test_basic_csv(self):
        buf = io.StringIO()
        rows = [["name", "age"], ["Alice", "30"], ["Bob", "25"]]
        write_csv_rows(rows, out=buf)
        lines = buf.getvalue().strip().split("\n")
        assert len(lines) == 3
        assert "name" in lines[0]
        assert "Alice" in lines[1]

    def test_empty(self):
        buf = io.StringIO()
        write_csv_rows([], out=buf)
        assert buf.getvalue() == ""


class TestWriteOutput:
    def test_dispatch_txt(self):
        buf = io.StringIO()
        write_output([{"page": 1, "text": "hi"}], "txt", out=buf)
        assert "--- Page 1 ---" in buf.getvalue()

    def test_dispatch_json(self):
        buf = io.StringIO()
        write_output({"key": "val"}, "json", out=buf)
        assert json.loads(buf.getvalue()) == {"key": "val"}

    def test_dispatch_md(self):
        buf = io.StringIO()
        write_output([{"page": 1, "text": "hi"}], "md", out=buf)
        assert "## Page 1" in buf.getvalue()

    def test_dispatch_csv(self):
        buf = io.StringIO()
        write_output([["a", "b"], ["1", "2"]], "csv", out=buf)
        assert "a,b" in buf.getvalue()

    def test_unsupported_format(self):
        buf = io.StringIO()
        try:
            write_output([], "xml", out=buf)
            assert False, "Should have raised ValueError"
        except ValueError as e:
            assert "xml" in str(e)
