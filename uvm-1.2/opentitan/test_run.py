# SPDX-FileCopyrightText: 2026 Tao Liu
# SPDX-License-Identifier: Apache-2.0

from pathlib import Path
import tempfile
import unittest

from run import guard_quoted_scopes


class NominalSourceTest(unittest.TestCase):
    def test_unreachable_string_scope(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp) / "export"
            work.mkdir()
            source = work / "checks.sv"
            legal = '  $asserton(0, dut);\n'
            quoted = '  $assertoff(0, "dut");\n'
            source.write_text(legal + quoted)
            other = work / "other.sv"
            other.write_text(quoted)
            selection = {"files": source.name, "sites": 1}
            copies = guard_quoted_scopes(work, [source.name, other.name], selection)
            self.assertEqual(set(copies), {source.name})
            output = Path(copies[source.name].strip('"')).read_text().splitlines()
            self.assertEqual(output[0], legal.rstrip())
            self.assertTrue(output[1].lstrip().startswith('$fatal(1,'))
            self.assertEqual(source.read_text(), legal + quoted)
            self.assertEqual(other.read_text(), quoted)
            with self.assertRaisesRegex(ValueError, 'found 0'):
                guard_quoted_scopes(work, [other.name], selection)


if __name__ == "__main__":
    unittest.main()
