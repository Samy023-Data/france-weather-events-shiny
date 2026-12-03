import csv
import re
import unittest
from pathlib import Path

CSV_PATH = Path(__file__).resolve().parent.parent / "data" / "weather_events_france.csv"


class TestWeatherDataset(unittest.TestCase):
    def test_row_count_and_coordinates_valid(self) -> None:
        with CSV_PATH.open("r", encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
        self.assertEqual(len(rows), 7916)
        for r in rows:
            self.assertRegex(r["date_event"], r"^\d{4}-\d{2}-\d{2}$")
            lat, lon = float(r["latitude"]), float(r["longitude"])
            self.assertTrue(41.0 <= lat <= 52.0, f"Latitude hors France : {lat}")
            self.assertTrue(-6.0 <= lon <= 10.0, f"Longitude hors France : {lon}")

    def test_app_r_uses_modern_packages_only(self) -> None:
        app_code = (Path(__file__).resolve().parent.parent / "app.R").read_text(encoding="utf-8")
        for deprecated in ("rgdal", "maptools"):
            self.assertNotIn(deprecated, app_code)
        self.assertIn("shinyApp(ui = ui, server = server)", app_code)


if __name__ == "__main__":
    unittest.main()
