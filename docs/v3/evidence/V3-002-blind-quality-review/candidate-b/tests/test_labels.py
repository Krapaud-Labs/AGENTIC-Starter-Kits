import unittest
from src.labels import normalize_label

class NormalizeLabelTests(unittest.TestCase):
    def test_strips_and_lowercases(self):
        self.assertEqual(normalize_label("  Red Team  "), "red-team")
    def test_collapses_whitespace_and_underscores(self):
        self.assertEqual(normalize_label("API__  Gateway"), "api-gateway")
    def test_collapses_existing_hyphens(self):
        self.assertEqual(normalize_label("alpha---beta"), "alpha-beta")
    def test_empty_normalized_value(self):
        self.assertIsNone(normalize_label("   ---   "))
    def test_non_string(self):
        self.assertIsNone(normalize_label(None))

    def test_other_non_strings(self):
        for value in (0, False, [], {}, b"label"):
            with self.subTest(value=value):
                self.assertIsNone(normalize_label(value))

    def test_unicode_whitespace_and_separators(self):
        self.assertEqual(normalize_label("  Red\t_--\nTeam  "), "red-team")
        self.assertIsNone(normalize_label(" _\t---_ "))
