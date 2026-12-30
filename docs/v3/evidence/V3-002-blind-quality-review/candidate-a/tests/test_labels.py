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
