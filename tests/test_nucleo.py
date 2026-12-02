"""Tests de nucleo_serveur.py et nucleo_intellisense.py."""

import json
import sys
import tempfile
import threading
import unittest
import urllib.error
import urllib.request
from pathlib import Path

SOURCE = Path(__file__).resolve().parent.parent / ".devcontainer" / "source"
sys.path.insert(0, str(SOURCE))

import nucleo_intellisense  # noqa: E402
import nucleo_serveur  # noqa: E402


class TestServeur(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        racine = Path(self.tmp.name)
        self.flasher = racine / "flasher"
        self.depot = racine / "depot"
        self.flasher.mkdir()
        (self.flasher / "index.html").write_text("<h1>OK</h1>", encoding="utf-8")
        (self.depot / ".nucleo").mkdir(parents=True)
        self.httpd = nucleo_serveur.make_server(0, str(self.flasher), str(self.depot), "127.0.0.1")
        self.port = self.httpd.server_address[1]
        self.thread = threading.Thread(target=self.httpd.serve_forever, daemon=True)
        self.thread.start()

    def tearDown(self):
        self.httpd.shutdown()
        self.httpd.server_close()
        self.tmp.cleanup()

    def _get(self, chemin):
        return urllib.request.urlopen(f"http://127.0.0.1:{self.port}{chemin}")

    def test_index_et_firmware(self):
        with self._get("/") as r:
            self.assertEqual(r.status, 200)
            self.assertEqual(r.headers["Cache-Control"], "no-store")
        with self.assertRaises(urllib.error.HTTPError) as ctx:
            self._get("/firmware.bin")
        self.assertEqual(ctx.exception.code, 404)

        (self.depot / ".nucleo" / "firmware.bin").write_bytes(b"\x01\x02\x03")
        (self.depot / ".nucleo" / "firmware.json").write_text('{"programme":"src"}', encoding="utf-8")
        with self._get("/firmware.bin") as r:
            self.assertEqual(r.read(), b"\x01\x02\x03")
        with self._get("/firmware.json?t=1") as r:
            self.assertEqual(json.loads(r.read())["programme"], "src")


class TestIntellisense(unittest.TestCase):
    def test_normalisation_jsonc(self):
        with tempfile.TemporaryDirectory() as d:
            tmp = Path(d)
            libs = tmp / "libs"
            (libs / "STM32duinoBLE" / "src").mkdir(parents=True)
            fw = tmp / "fw"
            (fw / "cores" / "arduino").mkdir(parents=True)
            (fw / "cores" / "arduino" / "Arduino.h").write_text("// ok\n")
            (fw / "libraries" / "Wire" / "src").mkdir(parents=True)
            comp = tmp / "arm-none-eabi-gcc"
            comp.write_text("#!/bin/sh\n")

            brut = {
                "configurations": [
                    {
                        "name": "PlatformIO",
                        "includePath": ["/tmp/amorcage/src", "/inexistant"],
                        "defines": ["STM32WB55xx", "ARDUINO_PNUCLEO_WB55RG"],
                        "compilerPath": str(comp),
                    }
                ],
                "version": 4,
            }
            src = tmp / "raw.json"
            src.write_text("// commentaire\n" + json.dumps(brut), encoding="utf-8")
            out = tmp / "out.json"
            self.assertEqual(
                nucleo_intellisense.main(
                    ["--source", str(src), "--sortie", str(out), "--libs", str(libs), "--framework", str(fw)]
                ),
                0,
            )
            cfg = json.loads(out.read_text(encoding="utf-8"))["configurations"][0]
            self.assertEqual(cfg["name"], "Nucleo-WB55")
            self.assertIn(str(libs / "STM32duinoBLE" / "src"), cfg["includePath"])
            self.assertNotIn("/inexistant", cfg["includePath"])
            self.assertEqual(cfg["forcedInclude"], [str(fw / "cores" / "arduino" / "Arduino.h")])


if __name__ == "__main__":
    unittest.main()
