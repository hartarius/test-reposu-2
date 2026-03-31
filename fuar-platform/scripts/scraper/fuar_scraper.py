#!/usr/bin/env python3
"""
fuartakip.com Fuar Scraper v4
Her fuar detay sayfasından title parse ederek veri çeker.
"""

import requests
from bs4 import BeautifulSoup
import json
import re
from datetime import datetime
from typing import Optional
import time
from concurrent.futures import ThreadPoolExecutor, as_completed

ENCODING = "windows-1254"
BASE_URL = "https://fuartakip.com/fuarlar"
YABANCI_URL = f"{BASE_URL}/fuartakvimi.asp?yer=yabanci"
YERLI_URL = f"{BASE_URL}/fuartakvimi.asp?yer=yerli"
DETAIL_URL = f"{BASE_URL}/fuarturdetay.asp?ID="

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36",
}

SECTOR_TO_CATEGORY = {
    "mobilya": "mobilya-dekorasyon",
    "ahşap": "mobilya-dekorasyon",
    "dekorasyon": "mobilya-dekorasyon",
    "otomotiv": "otomotiv",
    "araç": "otomotiv",
    "oto ": "otomotiv",
    "yedek parça": "otomotiv",
    "otomobil": "otomotiv",
    "makine": "makine-endustri",
    "endüstri": "makine-endustri",
    "sanayi": "makine-endustri",
    "üretim": "makine-endustri",
    "gıda": "gida-icecek",
    "içecek": "gida-icecek",
    "yiyecek": "gida-icecek",
    "food": "gida-icecek",
    "tarım": "tarim",
    "hayvancılık": "tarim",
    "agriculture": "tarim",
    "tekstil": "tekstil-moda",
    "moda": "tekstil-moda",
    "giyim": "tekstil-moda",
    "deri": "tekstil-moda",
    "fashion": "tekstil-moda",
    "inşaat": "insaat-yapi",
    "yapı": "insaat-yapi",
    "beton": "insaat-yapi",
    "yapi": "insaat-yapi",
    "mimari": "insaat-yapi",
    "construction": "insaat-yapi",
    "teknoloji": "teknoloji",
    "bilişim": "teknoloji",
    "yazılım": "teknoloji",
    "elektronik": "teknoloji",
    "it ": "teknoloji",
    "enerji": "enerji",
    "güneş": "enerji",
    "rüzgar": "enerji",
    "elektrik": "enerji",
    "energy": "enerji",
    "sağlık": "saglik-medikal",
    "medikal": "saglik-medikal",
    "tıbbi": "saglik-medikal",
    "ilaç": "saglik-medikal",
    "medical": "saglik-medikal",
    "turizm": "turizm-otelcilik",
    "otel": "turizm-otelcilik",
    "seyahat": "turizm-otelcilik",
    "travel": "turizm-otelcilik",
    "güzellik": "guzellik-kozmetik",
    "kozmetik": "guzellik-kozmetik",
    "beauty": "guzellik-kozmetik",
    "savunma": "savunma-havacilik",
    "havacılık": "savunma-havacilik",
    "uzay": "savunma-havacilik",
    "askeri": "savunma-havacilik",
    "ambalaj": "ambalaj-plastik",
    "plastik": "ambalaj-plastik",
    "kauçuk": "ambalaj-plastik",
    "packaging": "ambalaj-plastik",
    "eğitim": "egitim",
    "education": "egitim",
    "su ": "enerji",
    "atık": "enerji",
    "çevre": "enerji",
    "water": "enerji",
    "environment": "enerji",
    "ısıtma": "enerji",
    "soğutma": "enerji",
    "havalandırma": "enerji",
    "hvac": "enerji",
}


def get_category_slug(text: str) -> str:
    if not text:
        return "diger"
    text_lower = text.lower()
    for keyword, category in SECTOR_TO_CATEGORY.items():
        if keyword in text_lower:
            return category
    return "diger"


def parse_title(title: str) -> Optional[dict]:
    """
    Parse title like: "Interzum Guangzhou Mobilya Dekorasyon fuarı Guangzhou ÇİN 28.03.2026-31.03.2026"
    Or: "Fair Name sektör fuarı City COUNTRY DD.MM.YYYY-DD.MM.YYYY"
    """
    if not title:
        return None

    # Find dates at end: DD.MM.YYYY-DD.MM.YYYY or DD.MM.YYYY
    date_pattern = r"(\d{2})\.(\d{2})\.(\d{4})\s*[-–]\s*(\d{2})\.(\d{2})\.(\d{4})"
    date_match = re.search(date_pattern, title)

    if date_match:
        start_day, start_month, start_year = (
            date_match.group(1),
            date_match.group(2),
            date_match.group(3),
        )
        end_day, end_month, end_year = (
            date_match.group(4),
            date_match.group(5),
            date_match.group(6),
        )
        start_date = f"{start_year}-{start_month}-{start_day}"
        end_date = f"{end_year}-{end_month}-{end_day}"
        before_date = title[: date_match.start()].strip()
    else:
        # Try single date
        single_pattern = r"(\d{2})\.(\d{2})\.(\d{4})"
        single_match = re.search(single_pattern, title)
        if single_match:
            day, month, year = (
                single_match.group(1),
                single_match.group(2),
                single_match.group(3),
            )
            start_date = end_date = f"{year}-{month}-{day}"
            before_date = title[: single_match.start()].strip()
        else:
            return None

    # Parse before_date: "Interzum Guangzhou Mobilya Dekorasyon fuarı Guangzhou ÇİN"
    # Usually: name + sector + "fuarı" + city + COUNTRY

    # Find country (usually UPPERCASE at end)
    country_match = re.search(
        r"\s+([A-ZÇĞİÖŞÜ]{2,}[A-Za-zÇçĞğİıÖöŞşÜü]*)$", before_date
    )
    country = country_match.group(1) if country_match else ""

    if country_match:
        before_country = before_date[: country_match.start()].strip()
    else:
        before_country = before_date

    # Find city before country (usually last word before country)
    words = before_country.split()
    city = ""
    name_parts = words

    if words:
        # Last word might be city
        potential_city = words[-1]
        # If it's not a common word like "fuarı", "fair", etc.
        if potential_city.lower() not in [
            "fuarı",
            "fuari",
            "fair",
            "expo",
            "show",
            "ve",
            "and",
            "of",
        ]:
            city = potential_city
            name_parts = words[:-1]

    # Join remaining as name
    name = " ".join(name_parts).strip()

    # Clean name - remove "fuarı" suffix
    name = re.sub(
        r"\s*(fuarı|fuari|fair|expo|show)\s*$", "", name, flags=re.IGNORECASE
    ).strip()

    # Get category from original title
    category = get_category_slug(title)

    return {
        "name": name,
        "city": city,
        "country": country,
        "start_date": start_date,
        "end_date": end_date,
        "category_slug": category,
    }


def fetch_fair_ids(url: str) -> set:
    """Fetch all fair IDs from a list page."""
    ids = set()
    try:
        r = requests.get(url, headers=HEADERS, timeout=30)
        r.encoding = ENCODING
        soup = BeautifulSoup(r.text, "html.parser")

        links = soup.find_all("a", href=lambda x: x and "fuarturdetay" in x.lower())
        for link in links:
            href = link.get("href", "")
            match = re.search(r"ID=(\d+)", href, re.IGNORECASE)
            if match:
                ids.add(int(match.group(1)))
    except Exception as e:
        print(f"Error fetching IDs from {url}: {e}")
    return ids


def fetch_fair_detail(fair_id: int) -> Optional[dict]:
    """Fetch fair details from detail page."""
    url = f"{DETAIL_URL}{fair_id}"
    try:
        r = requests.get(url, headers=HEADERS, timeout=20)
        r.encoding = ENCODING
        soup = BeautifulSoup(r.text, "html.parser")

        # Get title
        title_tag = soup.find("title")
        if not title_tag:
            return None

        title = title_tag.get_text(strip=True)

        # Parse title
        fair = parse_title(title)
        if not fair:
            return None

        fair["external_id"] = fair_id
        fair["source"] = "fuartakip.com"
        fair["source_url"] = url

        # Try to get more details from page
        # Look for organizer
        text = soup.get_text()
        org_match = re.search(r"Organizatör\s*:\s*([^\n]+)", text)
        if org_match:
            fair["organizer"] = org_match.group(1).strip()[:200]

        # Look for sector
        sector_match = re.search(r"Sektör\s*:\s*([^\n]+)", text)
        if sector_match:
            fair["sector"] = sector_match.group(1).strip()[:100]
            # Update category based on sector if found
            fair["category_slug"] = get_category_slug(fair["sector"])

        return fair

    except Exception as e:
        print(f"Error fetching fair {fair_id}: {e}")
        return None


def scrape_all_fairs() -> list[dict]:
    """Scrape all fairs."""
    all_ids = set()

    print("Collecting fair IDs...")

    # Get IDs from yabancı page
    print("  Yabancı fuarlar...")
    ids = fetch_fair_ids(YABANCI_URL)
    print(f"    Found {len(ids)} IDs")
    all_ids.update(ids)

    # Get IDs from yerli page
    print("  Yerli fuarlar...")
    ids = fetch_fair_ids(YERLI_URL)
    print(f"    Found {len(ids)} IDs")
    all_ids.update(ids)

    print(f"\nTotal unique IDs: {len(all_ids)}")

    # Fetch details for each fair
    print("\nFetching fair details...")
    fairs = []

    # Use thread pool for faster fetching
    with ThreadPoolExecutor(max_workers=5) as executor:
        futures = {executor.submit(fetch_fair_detail, fid): fid for fid in all_ids}

        done = 0
        for future in as_completed(futures):
            done += 1
            if done % 10 == 0:
                print(f"  Progress: {done}/{len(all_ids)}")

            fair = future.result()
            if fair:
                fairs.append(fair)

    print(f"\nSuccessfully parsed {len(fairs)} fairs")
    return fairs


def generate_sql_inserts(fairs: list[dict]) -> str:
    lines = [
        "-- Auto-generated fuar data from fuartakip.com",
        f"-- Generated: {datetime.now().isoformat()}",
        f"-- Total fairs: {len(fairs)}",
        "",
        "-- Ensure 'diger' category exists",
        "INSERT INTO categories (slug, name_tr, name_en, icon, color) VALUES",
        "  ('diger', 'Diğer', 'Other', 'ellipsis-horizontal', '#6B7280')",
        "ON CONFLICT (slug) DO NOTHING;",
        "",
        "-- Clear existing scraped fairs",
        "DELETE FROM fairs WHERE source = 'fuartakip.com';",
        "",
        "-- Insert fairs",
    ]

    for fair in fairs:
        name = fair.get("name", "").replace("'", "''")[:200]
        sector = fair.get("sector", "").replace("'", "''")[:200]
        start_date = fair.get("start_date")
        end_date = fair.get("end_date")
        city = fair.get("city", "").replace("'", "''")[:100]
        country = fair.get("country", "").replace("'", "''")[:100]
        category = fair.get("category_slug", "diger")
        source_url = fair.get("source_url", "").replace("'", "''")
        organizer = fair.get("organizer", "").replace("'", "''")[:200]

        if not start_date or not name:
            continue

        sql = f"""
INSERT INTO fairs (name, description, start_date, end_date, city, country, category_id, source, website, organizer, is_verified)
SELECT 
  '{name}',
  '{sector}',
  '{start_date}',
  '{end_date or start_date}',
  '{city}',
  '{country}',
  c.id,
  'fuartakip.com',
  '{source_url}',
  '{organizer}',
  false
FROM categories c WHERE c.slug = '{category}'
ON CONFLICT DO NOTHING;"""
        lines.append(sql)

    return "\n".join(lines)


def main():
    print("=" * 60)
    print("fuartakip.com Fuar Scraper v4")
    print("=" * 60)

    fairs = scrape_all_fairs()

    if not fairs:
        print("No fairs found!")
        return

    # Sort by date
    fairs.sort(key=lambda x: x.get("start_date", ""))

    # Filter 2026+
    valid = [f for f in fairs if f.get("start_date", "") >= "2026-01-01"]
    print(f"\nFairs with valid dates (2026+): {len(valid)}")

    # Save JSON
    with open("fairs_data.json", "w", encoding="utf-8") as f:
        json.dump(valid, f, ensure_ascii=False, indent=2)
    print("Saved to fairs_data.json")

    # Generate SQL
    sql = generate_sql_inserts(valid)
    with open("fairs_insert.sql", "w", encoding="utf-8") as f:
        f.write(sql)
    print("Generated SQL: fairs_insert.sql")

    # Sample output
    print("\n" + "=" * 60)
    print(f"Sample fairs (first 20 of {len(valid)}):")
    print("=" * 60)
    for fair in valid[:20]:
        print(f"\n[{fair['external_id']}] {fair['name']}")
        print(f"  Tarih: {fair['start_date']} - {fair['end_date']}")
        print(f"  Konum: {fair['city']}, {fair['country']}")
        print(f"  Kategori: {fair['category_slug']}")
        if fair.get("organizer"):
            print(f"  Organizatör: {fair['organizer'][:50]}...")


if __name__ == "__main__":
    main()
