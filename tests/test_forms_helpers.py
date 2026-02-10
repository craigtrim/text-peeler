"""Tests for forms extractor helper functions."""

from extractors.forms import _forms_to_text, _forms_to_csv, WIDGET_TYPES


class TestWidgetTypes:
    def test_known_types(self):
        assert WIDGET_TYPES[2] == "checkbox"
        assert WIDGET_TYPES[7] == "text"
        assert WIDGET_TYPES[3] == "combobox"

    def test_all_types_are_strings(self):
        for v in WIDGET_TYPES.values():
            assert isinstance(v, str)


class TestFormsToText:
    def test_single_field(self):
        fields = [{"page": 1, "field_name": "name", "field_type": "text", "value": "Alice"}]
        result = _forms_to_text(fields)
        assert len(result) == 1
        assert result[0]["page"] == 1
        assert "name (text): Alice" in result[0]["text"]

    def test_empty_value(self):
        fields = [{"page": 1, "field_name": "email", "field_type": "text", "value": None}]
        result = _forms_to_text(fields)
        assert "(empty)" in result[0]["text"]

    def test_multiple_pages(self):
        fields = [
            {"page": 1, "field_name": "a", "field_type": "text", "value": "1"},
            {"page": 2, "field_name": "b", "field_type": "text", "value": "2"},
        ]
        result = _forms_to_text(fields)
        assert len(result) == 2
        pages = [r["page"] for r in result]
        assert pages == [1, 2]

    def test_fields_with_choices(self):
        fields = [
            {
                "page": 1,
                "field_name": "state",
                "field_type": "combobox",
                "value": "CA",
                "choices": ["CA", "NY", "TX"],
            }
        ]
        result = _forms_to_text(fields)
        assert "choices=" in result[0]["text"]

    def test_empty_fields(self):
        result = _forms_to_text([])
        assert result == []


class TestFormsToCsv:
    def test_basic(self):
        fields = [
            {"page": 1, "field_name": "name", "field_type": "text", "value": "Alice"},
            {"page": 1, "field_name": "age", "field_type": "text", "value": "30"},
        ]
        rows = _forms_to_csv(fields)
        assert rows[0] == ["page", "field_name", "field_type", "value"]
        assert len(rows) == 3
        assert rows[1] == [1, "name", "text", "Alice"]

    def test_null_value(self):
        fields = [{"page": 1, "field_name": "x", "field_type": "text", "value": None}]
        rows = _forms_to_csv(fields)
        assert rows[1][3] == ""

    def test_empty_fields(self):
        rows = _forms_to_csv([])
        assert len(rows) == 1  # header only
