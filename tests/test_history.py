"""Tests for the history logic. Run with: /usr/bin/python3 -m unittest -v"""

import importlib.machinery
import importlib.util
import os
import unittest

SCRIPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "clipkeep")
loader = importlib.machinery.SourceFileLoader("clipkeep", SCRIPT)
spec = importlib.util.spec_from_loader("clipkeep", loader)
clipkeep = importlib.util.module_from_spec(spec)
loader.exec_module(clipkeep)

History, Item = clipkeep.History, clipkeep.Item


def texts(history):
    return [item.text for item in history.items]


class HistoryTest(unittest.TestCase):
    def test_newest_first(self):
        h = History()
        for word in ("a", "b", "c"):
            h.add(Item(text=word))
        self.assertEqual(texts(h), ["c", "b", "a"])

    def test_keeps_only_ten(self):
        h = History()
        for n in range(11):
            h.add(Item(text=f"item {n}"))
        self.assertEqual(len(h), 10)
        self.assertEqual(h.items[0].text, "item 10")
        self.assertEqual(h.items[-1].text, "item 1")  # "item 0" fell off

    def test_default_limit_is_ten(self):
        self.assertEqual(clipkeep.MAX_ITEMS, 10)
        self.assertEqual(History().limit, 10)

    def test_copying_again_moves_to_top_without_duplicate(self):
        h = History()
        for word in ("a", "b", "c", "a"):
            h.add(Item(text=word))
        self.assertEqual(texts(h), ["a", "c", "b"])

    def test_ignores_empty_and_whitespace(self):
        h = History()
        self.assertFalse(h.add(Item(text="")))
        self.assertFalse(h.add(Item(text="  \n\t ")))
        self.assertFalse(h.add(Item(image=b"")))
        self.assertEqual(len(h), 0)

    def test_ignores_oversized(self):
        h = History()
        self.assertFalse(h.add(Item(text="x" * (clipkeep.MAX_TEXT_BYTES + 1))))
        self.assertFalse(h.add(Item(image=b"x" * (clipkeep.MAX_IMAGE_BYTES + 1))))
        self.assertEqual(len(h), 0)

    def test_images_dedupe_by_content_and_keep_path(self):
        h = History()
        h.add(Item(image=b"PNGDATA", path="/shots/one.png"))
        h.add(Item(text="between"))
        h.add(Item(image=b"PNGDATA"))  # same picture copied from another app
        self.assertEqual(len(h), 2)
        self.assertTrue(h.items[0].is_image)
        self.assertEqual(h.items[0].path, "/shots/one.png")

    def test_text_and_image_are_separate_entries(self):
        h = History()
        h.add(Item(text="PNGDATA"))
        h.add(Item(image=b"PNGDATA"))
        self.assertEqual(len(h), 2)

    def test_promote_remove_clear(self):
        h = History()
        for word in ("a", "b", "c"):
            h.add(Item(text=word))
        self.assertEqual(h.promote(2).text, "a")
        self.assertEqual(texts(h), ["a", "c", "b"])
        h.remove(1)
        self.assertEqual(texts(h), ["a", "b"])
        h.clear()
        self.assertEqual(len(h), 0)

    def test_preview_is_one_short_line(self):
        item = Item(text="first line\n   second line " + "x" * 200)
        preview = item.preview(40)
        self.assertNotIn("\n", preview)
        self.assertLessEqual(len(preview), 40)
        self.assertTrue(preview.startswith("first line second line"))


if __name__ == "__main__":
    unittest.main()
