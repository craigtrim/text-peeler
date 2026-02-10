"""Tests for tables extractor helper functions."""

from extractors.tables import _tables_to_csv, _tables_to_text


class TestTablesToText:
    def test_single_table(self):
        tables = [
            {
                "page": 1,
                "table": 1,
                "header": ["Name", "Age"],
                "rows": [["Alice", "30"], ["Bob", "25"]],
            }
        ]
        result = _tables_to_text(tables)
        assert len(result) == 1
        assert result[0]["page"] == 1
        assert "Name" in result[0]["text"]
        assert "Alice" in result[0]["text"]

    def test_multiple_tables_same_page(self):
        tables = [
            {"page": 1, "table": 1, "header": ["A"], "rows": [["1"]]},
            {"page": 1, "table": 2, "header": ["B"], "rows": [["2"]]},
        ]
        result = _tables_to_text(tables)
        assert len(result) == 1  # merged into one page
        assert "Table 1" in result[0]["text"]
        assert "Table 2" in result[0]["text"]

    def test_tables_across_pages(self):
        tables = [
            {"page": 1, "table": 1, "header": ["X"], "rows": [["a"]]},
            {"page": 3, "table": 1, "header": ["Y"], "rows": [["b"]]},
        ]
        result = _tables_to_text(tables)
        assert len(result) == 2
        pages = [r["page"] for r in result]
        assert pages == [1, 3]

    def test_none_header(self):
        tables = [{"page": 1, "table": 1, "header": None, "rows": [["a", "b"]]}]
        result = _tables_to_text(tables)
        assert len(result) == 1

    def test_empty_tables(self):
        result = _tables_to_text([])
        assert result == []


class TestTablesToCsv:
    def test_basic(self):
        tables = [
            {
                "page": 1,
                "table": 1,
                "header": ["Name", "Score"],
                "rows": [["Alice", "95"], ["Bob", "87"]],
            }
        ]
        rows = _tables_to_csv(tables)
        assert rows[0][:2] == ["page", "table"]
        assert "Name" in rows[0]
        assert len(rows) == 3  # header + 2 data rows

    def test_none_cells(self):
        tables = [
            {"page": 1, "table": 1, "header": ["A", None], "rows": [[None, "x"]]}
        ]
        rows = _tables_to_csv(tables)
        # None headers get replaced with col_N
        assert "col_1" in rows[0]
        # None cells get replaced with empty string
        assert rows[1][2] == ""

    def test_empty_tables(self):
        rows = _tables_to_csv([])
        assert len(rows) == 1  # placeholder header only
